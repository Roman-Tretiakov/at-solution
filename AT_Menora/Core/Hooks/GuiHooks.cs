using AT_Menora.Core.Api.Methods;
using AT_Menora.Core.Api.Models;
using AT_Menora.Core.Constants;
using AT_Menora.Core.WorkWithCore;
using Newtonsoft.Json;
using OpenQA.Selenium;
using System.Runtime.CompilerServices;
using System.Text.RegularExpressions;
using AT_Menora.Implementations.EntitiesConfig;
using TechTalk.SpecFlow;
using TechTalk.SpecFlow.Bindings;
using CollectionExtensions = Castle.Core.Internal.CollectionExtensions;
using AT_Menora.Core.Models;
using AT_Menora.HelperProject.Context;
using AT_Menora.HelperProject;
using static AT_Menora.HelperProject.SeleniumWrapper;
using AT_Menora.Implementations.GuiImplement;

namespace AT_Menora.Core.Hooks
{
    [Binding]
    public sealed class GuiHooks : Steps
    {
        private readonly ScenarioContext _scenarioContext;
        private static int _countOfScenario;
        private readonly string FacebookLoginButtonName = "Login with Facebook";

        private bool _isAfterScenarioStarted;

        private string AgentTabsLink { get; set; }
        private string PageName { get; set; } = null;
        private string TabName { get; set; } = string.Empty;
        private string RoleName { get; set; }
        private bool IsAuthorized { get; set; } = false;
        private string EntityType { get; set; } = "user";
        private string ProviderType { get; set; } = string.Empty;

        private string AdminNumber { get; set; }
        private string ClientNumber { get; set; }
        private string AgentNumber { get; set; }

        private string AgentTabName { get; set; }

        public static readonly string AdminDomain = EnvParams.GetDomainUrlByRole(EntityRole.Admin);
        public static readonly string AgentDomain = EnvParams.GetDomainUrlByRole(EntityRole.Agent);
        public static readonly string ClientDomain = EnvParams.GetDomainUrlByRole(EntityRole.Client);

        private object Token { get; set; }

        public GuiHooks(ScenarioContext scenarioContext)
        {
            _scenarioContext = scenarioContext;
        }

        #region BeforeScenario

        #region TimeoutBlock

        private async void RunTimeout(Thread thread) =>
            await Task.Run(() => UseTimeout(thread));

        private void UseTimeout(Thread thread)
        {
            for (var i = 0; i < Constants.Constants.Timeout * 4; i++)
            {
                Thread.Sleep(250);
                if (_isAfterScenarioStarted)
                    return;
            }
            thread.Interrupt();
        }

        #endregion

        [BeforeScenario(Order = 1)]
        [MethodImpl(MethodImplOptions.Synchronized)]
        public void BeforeScenario()
        {
            // Write all tags.
            var featureTags = string.Concat("@", string.Join(" @", FeatureContext.FeatureInfo.Tags)).TrimEnd('@');
            var scenarioTags = string.Concat("@", string.Join(" @", ScenarioContext.ScenarioInfo.Tags)).TrimEnd('@');

            if (!CollectionExtensions.IsNullOrEmpty(featureTags))
                Logger.Info(string.Concat("Feature tags: ", featureTags));
            if (!CollectionExtensions.IsNullOrEmpty(scenarioTags))
                Logger.Info(string.Concat("Scenario tags: ", scenarioTags));

            ScenarioDictionary.Add(Context.ScenarioAdmins, new Dictionary<string, object>());
            ScenarioDictionary.Add(Context.ScenarioAgents, new Dictionary<string, object>());
            ScenarioDictionary.Add(Context.ScenarioClients, new Dictionary<string, object>());
            ScenarioDictionary.Add(Context.ScenarioGroups, new Dictionary<string, object>());
            ScenarioDictionary.Add(Context.ScenarioChannels, new Dictionary<string, object>());
            ScenarioDictionary.Add(Context.AreThereScenarioActiveDialogs, new Dictionary<string, object>());
            ScenarioDictionary.Add(Context.CurrentSystemLanguage, "En");
        }

        #endregion

        #region AfterScenario

        [AfterScenario(Order = int.MinValue + 1)]
        public void AfterScenarioLoggerCount()
        {
            _isAfterScenarioStarted = true;
            _countOfScenario++;

            Logger.Info($"Scenario #{_countOfScenario} was run.");
        }

        [AfterScenario(Order = 2)]
        public void AfterScenarioUnLockEntities()
        {
            //Agents
            if (ScenarioDictionary.TryGetValue(Context.ScenarioAgents, out Dictionary<string, object> agents) && !agents.IsNull())
            {
                foreach (var agent in agents.Values)
                    UseEntity.UnLockEntityInDb(EntityRole.Agent, agent);

                Logger.Info("All test agents were unlocked in locals DB");
            }
        }

        #endregion

        #region AfterFeature

        [AfterFeature(Order = int.MinValue + 1)]
        [MethodImpl(MethodImplOptions.Synchronized)]
        public static void AfterFeatureUnlockAdmins()
        {
            if (FeatureDictionary.Current.Count > 0)
            {
                //SuperAdmin:
                if (FeatureDictionary.TryGetValue(Context.CurrentSuperAdmin, out Admin admin) && !admin.IsNull())
                    UseEntity.UnLockEntityInDb(EntityRole.Admin, admin);
            }
        }

        [AfterFeature(Order = int.MaxValue - 1)]
        [MethodImpl(MethodImplOptions.Synchronized)]
        public static void AfterFeatureCloseWebDriversAndClearDictionary()
        {
            if (FeatureDictionary.Current.Count > 0)
            {
                if (FeatureDictionary.Current.ContainsKey(Context.WebDriver))
                    WebDriverHelper.CloseWebDriver(FeatureDictionary.Get<IWebDriver>(Context.WebDriver));

                FeatureDictionary.Clear();
            }
        }

        #endregion

        #region BeforeStep

        [BeforeStep(Order = 0)]
        public void BeforeStep()
        {
            GetStepInfo(_scenarioContext.StepContext.StepInfo.Text);
            if (PageName != null) ScenarioDictionary.Add("pageName", PageName);
            if (TabName != null) ScenarioDictionary.Add("tabName", TabName);
            if (EntityType != null) ScenarioDictionary.Add("entityType", EntityType);
            if (IsAuthorized) ScenarioDictionary.Add("isAuthorized", IsAuthorized);
            if (ProviderType != null) ScenarioDictionary.Add("providerType", ProviderType);

            #region GUI scenarios
            //Given GUI scenario
            if ((_scenarioContext.StepContext.StepInfo.StepDefinitionType == StepDefinitionType.Given || _scenarioContext.StepContext.StepInfo.StepDefinitionType == StepDefinitionType.When)
                && (_scenarioContext.StepContext.StepInfo.Text.EndsWith("(Gui)") || _scenarioContext.StepContext.StepInfo.Text.EndsWith("(Universal)")))
            {
                if (PageName is { Length: > 0 })
                {
                    GoToUrl(PageName);
                    ClearWebStorage(StorageType.localStorage);
                    RefreshPage(false);
                    WaitPageIsLoaded();

                    if (IsAuthorized)
                    {
                        switch (ProviderType.ToLower())
                        {
                            case "local": case "'local'": AuthorizationLocal("Gui", Enum.Parse<EntityRole>(RoleName, true)); break;
                            case "facebook": case "'facebook'": AuthorizationByFacebook(); break;
                            default: throw new Exception("This authorization type is not valid");
                        }
                    }
                }

                if (TabName is { Length: > 0 }) SelectTab();
            }

            #endregion

            #region API Scenarios

            // Given API scenario
            if ((_scenarioContext.StepContext.StepInfo.StepDefinitionType == StepDefinitionType.Given || _scenarioContext.StepContext.StepInfo.StepDefinitionType == StepDefinitionType.When)
                && _scenarioContext.StepContext.StepInfo.Text.EndsWith("(Api)"))
            {
                if (PageName != null)
                {
                    //if (PageName.Contains(TestContext.Parameters.Get("url"))) TabName = "dialogs";
                    if (IsAuthorized)
                    {
                        switch (ProviderType.ToLower())
                        {
                            case "local":
                            case "'local'":
                                AuthorizationLocal("Api", Enum.Parse<EntityRole>(RoleName, true));
                                GoToUrlWithDataInStorage(PageName, Constants.Constants.AgentStartPage,
                                    StorageType.localStorage, null, Token);
                                break;
                            case "facebook":
                            case "'facebook'":
                                GoToUrl(PageName);
                                AuthorizationByFacebook();
                                break;
                            default: throw new Exception("This authorization type is not valid");
                        }
                    }

                    WaitPageIsLoaded();
                    if (TabName is { Length: > 0 }) SelectTab();
                }
            }

            #endregion

            // Then GUI scenario
            if (_scenarioContext.StepContext.StepInfo.StepDefinitionType == StepDefinitionType.Then
                && (_scenarioContext.StepContext.StepInfo.Text.EndsWith("(Gui)") || _scenarioContext.StepContext.StepInfo.Text.EndsWith("(Universal)")))
            {
                if (AgentTabName is { Length: > 0 })
                {

                    switch (AgentTabName!.ToLower())
                    {
                        case "all":

                            break;
                        case "new":

                            break;
                        case "active":

                            break;
                        case "assigned":

                            break;
                        case "finished":

                            break;
                        default:
                            throw new ArgumentException($"Tab with name '{AgentTabName}' is not valid on agent page. ");
                    }
                }
                else if (TabName is { Length: > 0 })
                    SelectTab();
            }
        }

        #endregion

        #region AfterStep

        [AfterStep(Order = 0)]
        public void AfterStep()
        {
            TabName = null;
            RoleName = null;
            ProviderType = null;
            EntityType = null;
            IsAuthorized = false;
            PageName = null;
            AgentTabsLink = null;
            AgentTabName = null;
        }

        #endregion

        #region PrivateMethods

        private void SelectTab()
        {

        }

        private void GetStepInfo(string stepText)
        {
            const string tabNamePattern = @"(.*\s)? on (?<tabName>\w+(?: \w+){0,2}) [Tt]ab .*";
            const string agentTabNamePattern = @"on (?<agentTabName>\w+) dialogs [Tt]ab";
            const string pageNamePattern = @"(.*\s)?(\son\s)?(?<pageName>\w+(?: \w+){0,2}) [Pp]age .*";
            const string linkAddressPattern = @".+ on (?<pageName>.+) page in (?<tabName>.+) tab";
            const string roleNamePattern = @"(.*\s)? [Rr]ole '?\s{0,}(?<user>(?<userRole>[a-zA-Z]+)\s?[0-9]{0,3})\s{0,}'?\s{0,1}[Hh]as .*";
            const string authorizedPattern = @"(.\s)? [Hh]as (?<authType>[Uu]{0,}n{0,}[Aa]ut\w+) .*";
            const string entityTypePattern = @"(?<entityType>^\b(?:[Uu]ser|[Bb]rand|[Cc]hannel|[Gg]roup))(\s.*)";
            const string providerPattern = @"([Aa]sk[Mm]e [Ss]ystem\s)?[Uu]sing '{0,1}(?<provider>\w+)'{0,1} account .*";
            const string lockUserPattern = @"'\s{0,}(?<userNumber>(?<role>[Aa]dmin|[Aa]gent|[Cc]lient)\s*[0-9]{0,3})\s{0,}'(?:\s+has|with)\s+following parameters";

            var tabName = new Regex(tabNamePattern).Matches(stepText);
            var agentTabName = new Regex(agentTabNamePattern).Matches(stepText);
            var pageName = new Regex(pageNamePattern).Matches(stepText);
            var linkAddress = new Regex(linkAddressPattern).Matches(stepText);
            var roleName = new Regex(roleNamePattern).Matches(stepText);
            var authorizeType = new Regex(authorizedPattern).Matches(stepText);
            var entityType = new Regex(entityTypePattern).Matches(stepText);
            var providerType = new Regex(providerPattern).Matches(stepText);
            var lockUser = new Regex(lockUserPattern).Matches(stepText);

            if (linkAddress.Count > 0)
            {
                var page = linkAddress[0].Groups["pageName"].Value.ToLower();
                var tab = linkAddress[0].Groups["tabName"].Value.ToLower();
                Dictionary<string, string>? dictionary = null;//urls

                AgentTabsLink = string.Concat(AgentDomain,
                    dictionary.First(kv => kv.Key.ToLower().Equals(page)).Value,
                    dictionary.First(kv => kv.Key.ToLower().Equals(tab)).Value);

                TabName = dictionary.First(kv => kv.Key.ToLower().Equals(tab)).Value.Trim('/');
            }

            if (roleName.Count > 0)
            {
                var userRole = roleName[0].Groups["userRole"].ToString().ToLower();
                var user = roleName[0].Groups["user"].ToString().ToLower().Trim();

                switch (userRole)
                {
                    case "admin":
                        PageName = AdminDomain;
                        RoleName = "Admin";
                        AdminNumber = user;
                        break;
                    case "agent":
                        PageName = AgentDomain;
                        RoleName = "Agent";
                        AgentNumber = user;
                        break;
                }

                ScenarioDictionary.Add(Constants.Constants.UserRole, RoleName);
                Logger.Info($"Test is launched on page: {PageName}");
            }

            if (authorizeType.Count > 0)
            {
                IsAuthorized = authorizeType[0].Groups["authType"].ToString().ToLower() switch
                {
                    "authorized" => true,
                    "unauthorized" => false,
                    _ => throw new Exception("This authorize type is not valid"),
                };
            }

            if (pageName.Count > 0)
            {
                switch (pageName[0].Groups["pageName"].ToString().ToLower())
                {
                    case "admin": PageName = AdminDomain; break;
                    case "agent": PageName = AgentDomain; break;
                    default: throw new Exception("This page name is not valid"); ;
                }
            }

            if (tabName.Count > 0)
            {
                TabName = tabName[0].Groups["tabName"].ToString().ToLower();
            }

            if (agentTabName.Count > 0)
                AgentTabName = agentTabName[0].Groups["agentTabName"].ToString().ToLower();

            if (entityType.Count > 0)
            {
                EntityType = entityType[0].Groups["entityType"].ToString().ToLower() switch
                {
                    "user" => "user",
                    "brand" => "brand",
                    "channel" => "channel",
                    "group" => "group",
                    _ => throw new Exception($"Entity with type {entityType[0].Groups["entityType"]} doesn't exist"),
                };
            }

            if (providerType.Count > 0)
            {
                ProviderType = providerType[0].Groups["provider"].ToString().ToLower() switch
                {
                    "local" => "local",
                    "google" => "google",
                    "facebook" => "facebook",
                    _ => throw new Exception($"Entity with type {entityType[0].Groups["entityType"]} doesn't exist"),
                };
            }
        }

        public void AuthorizationLocal(string implementType, EntityRole role)
        {
            var userNumber = role switch
            {
                EntityRole.Agent => AgentNumber,
                EntityRole.Client => ClientNumber,
                EntityRole.Admin => AdminNumber,
                _ => null
            };

            switch (implementType.ToLower())
            {
                case "gui":
                    if (role is EntityRole.Admin | role is EntityRole.Agent)
                        new RegistrationByLoginAndPasswordImplement().LocalAuthorizationGui(role, userNumber);
                    break;

                case "api":
                    switch (role)
                    {
                        case EntityRole.Admin:
                            {
                                Admin admin;
                                var scenarioAdmins = ScenarioDictionary.Get<Dictionary<string, object>>(Context.ScenarioAdmins);

                                if (scenarioAdmins != null && scenarioAdmins.ContainsKey(userNumber))
                                {
                                    admin = (Admin)scenarioAdmins[userNumber];
                                }
                                else
                                {
                                    admin = UseEntity.LockEntityInDb<Admin>(role);
                                    ScenarioDictionary.AddKeyAndValueToExistDictionary(Context.ScenarioAdmins, userNumber, admin);
                                }

                                Token = admin.AccessToken;

                                ScenarioDictionary.Add(Context.CurrentSuperAdmin, admin);
                                break;
                            }

                        case EntityRole.Agent:
                            {
                                Agent agent;
                                var scenarioAgents = ScenarioDictionary.Get<Dictionary<string, object>>(Context.ScenarioAgents);

                                if (scenarioAgents != null && scenarioAgents.ContainsKey(userNumber))
                                {
                                    agent = (Agent)scenarioAgents[userNumber];
                                }
                                else
                                {
                                    agent = UseEntity.LockEntityInDb<Agent>(role);
                                    ScenarioDictionary.AddKeyAndValueToExistDictionary(Context.ScenarioAgents, userNumber, agent);
                                }

                                Token = new ApiMethods().GetWebStorageAccessToken(agent);
                                agent.AccessToken = JsonConvert.DeserializeObject<AccessToken>((string)Token).Token;

                                ScenarioDictionary.Add(Context.CurrentAgent, agent);
                                break;
                            }

                        default:
                            throw new ArgumentException($"Role '{role}' is not valid during local authorization. ");
                    }
                    break;

                default: throw new Exception($"Implement type '{implementType}' is not valid. ");
            }
        }

        private void AuthorizationByFacebook()
        {
            //var askMeInterfaces = new Implementations.All_Interfaces.AskMeInterfaces();
            //var login = EnvironmentConfig.Config.GetUserName();
            //var password = EnvironmentConfig.Config.GetUserPassword();
            //askMeInterfaces.AuthorizationByFacebookGui.ClickLoginButton(FacebookLoginButtonName.ToLower());
            //askMeInterfaces.AuthorizationByFacebookGui.FillEmailAndPasswordFields(login, password);
        }

        private void CloseAndDeleteWebDriver()
        {
            if (FeatureDictionary.Current.ContainsKey(Context.WebDriver))
                try
                {
                    WebDriverHelper.AfterScenario(FeatureDictionary.Get<IWebDriver>(Context.WebDriver));
                }
                catch {/*ignore*/}

            //if (FeatureDictionary.Current.ContainsKey(Context.WebDriver))
            //WebDriverHelper.CloseWebDriver(FeatureDictionary.Get<IWebDriver>(Context.WebDriver));
        }

        #endregion
    }
}