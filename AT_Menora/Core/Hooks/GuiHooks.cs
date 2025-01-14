using AT_Menora.Core.Constants;
using AT_Menora.Core.Models;
using AT_Menora.Core.WorkWithCore;
using AT_Menora.HelperProject;
using AT_Menora.HelperProject.Context;
using AT_Menora.Implementations.EntitiesConfig;
using AT_Menora.Implementations.GuiImplement;
using OpenQA.Selenium;
using System.Runtime.CompilerServices;
using System.Text.RegularExpressions;
using TechTalk.SpecFlow;
using TechTalk.SpecFlow.Bindings;
using static AT_Menora.HelperProject.SeleniumWrapper;
using CollectionExtensions = Castle.Core.Internal.CollectionExtensions;

namespace AT_Menora.Core.Hooks
{
    [Binding]
    public sealed class GuiHooks : TechTalk.SpecFlow.Steps
    {
        private readonly ScenarioContext _scenarioContext;
        private static int _countOfScenario;

        private bool _isAfterScenarioStarted;

        private string PageName { get; set; }
        private string RoleName { get; set; }
        private bool IsAuthorized { get; set; } 
        private string EntityType { get; set; } = "user";
        private string ProviderType { get; set; } = string.Empty;

        private string AdminNumber { get; set; }
        private string AgentNumber { get; set; }


        private static readonly string AppDomain = EnvParams.GetDomainUrlByRole(EntityRole.Admin);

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

        //[AfterScenario(Order = 2)]
        //public void AfterScenarioUnLockEntities()
        //{
        //    //Agents
        //    if (ScenarioDictionary.TryGetValue(Context.ScenarioAgents, out Dictionary<string, object> agents) && !agents.IsNull())
        //    {
        //        foreach (var agent in agents.Values)
        //            UseEntity.UnLockEntityInDb(EntityRole.Agent, agent);

        //        Logger.Info("All test agents were unlocked in locals DB");
        //    }
        //}

        #endregion

        #region AfterFeature

        //[AfterFeature(Order = int.MinValue + 1)]
        //[MethodImpl(MethodImplOptions.Synchronized)]
        //public static void AfterFeatureUnlockAdmins()
        //{
        //    if (FeatureDictionary.Current.Count > 0)
        //    {
        //        //SuperAdmin:
        //        if (FeatureDictionary.TryGetValue(Context.CurrentSuperAdmin, out Admin admin) && !admin.IsNull())
        //            UseEntity.UnLockEntityInDb(EntityRole.Admin, admin);
        //    }
        //}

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
            if (EntityType != null) ScenarioDictionary.Add("entityType", EntityType);
            if (IsAuthorized) ScenarioDictionary.Add("isAuthorized", IsAuthorized);
            if (ProviderType != null) ScenarioDictionary.Add("providerType", ProviderType);

            #region GUI scenarios

            //Given GUI scenario
            if ((_scenarioContext.StepContext.StepInfo.StepDefinitionType == StepDefinitionType.Given || _scenarioContext.StepContext.StepInfo.StepDefinitionType == StepDefinitionType.When)
                && (_scenarioContext.StepContext.StepInfo.Text.EndsWith("(Gui)") || _scenarioContext.StepContext.StepInfo.Text.EndsWith("(Universal)")))
            {
                if (IsAuthorized)
                    GoToUrl(AppDomain);

                //if (TabName is { Length: > 0 }) SelectTab();
            }

            #endregion

            #region API Scenarios

            // Given API scenario
            if ((_scenarioContext.StepContext.StepInfo.StepDefinitionType == StepDefinitionType.Given || _scenarioContext.StepContext.StepInfo.StepDefinitionType == StepDefinitionType.When)
                && _scenarioContext.StepContext.StepInfo.Text.EndsWith("(Api)"))
            {
                //if (PageName != null)
                //{
                //    if (IsAuthorized)
                //    {
                //        switch (ProviderType.ToLower())
                //        {
                //            case "local":
                //            case "'local'":
                //                AuthorizationLocal("Api", Enum.Parse<EntityRole>(RoleName, true));
                //                GoToUrlWithDataInStorage(PageName, "", StorageType.localStorage, null, Token);
                //                break;
                //            default: throw new Exception("This authorization type is not valid");
                //        }
                //    }

                //    WaitPageIsLoaded();
                //    if (TabName is { Length: > 0 }) SelectTab();
                //}
            }

            #endregion

            // Then GUI scenario
            if (_scenarioContext.StepContext.StepInfo.StepDefinitionType == StepDefinitionType.Then
                && (_scenarioContext.StepContext.StepInfo.Text.EndsWith("(Gui)") || _scenarioContext.StepContext.StepInfo.Text.EndsWith("(Universal)")))
            {
                if (PageName is { Length: > 0 })
                    GoToUrl(AppDomain + PageName);
            }
        }

        #endregion

        #region AfterStep

        [AfterStep(Order = 0)]
        public void AfterStep()
        {
            RoleName = null;
            ProviderType = null;
            EntityType = null;
            IsAuthorized = false;
            PageName = null;
        }

        #endregion

        #region PrivateMethods

        private void GetStepInfo(string stepText)
        {
            const string pageNamePattern = @"(.*\s)?(\son\s)?(?<pageName>\w+(?: \w+){0,2}) [Pp]age .*";
            const string linkAddressPattern = @".+ on (?<pageName>.+) page in (?<tabName>.+) tab";
            const string authorizedPattern = @"[Uu]ser (?:.*)? has (?<authType>(?:un)?authorized) .*";

            var pageName = new Regex(pageNamePattern).Matches(stepText);
            var linkAddress = new Regex(linkAddressPattern).Matches(stepText);
            var authorizeType = new Regex(authorizedPattern).Matches(stepText);

            if (linkAddress.Count > 0)
            {
                var page = linkAddress[0].Groups["pageName"].Value.ToLower();
                Dictionary<string, string>? dictionary = null;//urls

                PageName = string.Concat(AppDomain,
                    dictionary.First(kv => kv.Key.ToLower().Equals(page)).Value);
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
                    case "admin": PageName = AppDomain; break;
                    default: throw new Exception("This page name is not valid"); ;
                }
            }
        }

        public void AuthorizationLocal(string implementType, EntityRole role)
        {
            var userNumber = role switch
            {
                EntityRole.Agent => AgentNumber,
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

                                ScenarioDictionary.Add(Context.CurrentAdmin, admin);
                                break;
                            }

                        default:
                            throw new ArgumentException($"Role '{role}' is not valid during local authorization. ");
                    }
                    break;

                default: throw new Exception($"Implement type '{implementType}' is not valid. ");
            }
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