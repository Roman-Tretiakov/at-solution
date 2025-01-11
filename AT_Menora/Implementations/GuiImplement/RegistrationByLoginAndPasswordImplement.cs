using AT_Menora.Core.Api.Methods;
using AT_Menora.Core.Constants;
using AT_Menora.Core.Models;
using AT_Menora.Core.WorkWithCore;
using AT_Menora.HelperProject;
using AT_Menora.HelperProject.Context;
using AT_Menora.Implementations.EntitiesConfig;
using static AT_Menora.HelperProject.SeleniumWrapper;

namespace AT_Menora.Implementations.GuiImplement
{
    public class RegistrationByLoginAndPasswordImplement
    {
        private readonly object registrationPage = new();
        //static readonly string pattern = "(testAgent|testClient|@gmail.com)";
        //WebUILibrary _webUI;


        public void OpenRegisterModalWindow(string role)
        {
            switch (role.ToLower())
            {
                case "admin": GoToUrl(EnvParams.GetDomainUrlByRole(EntityRole.Admin)); break;
                
            }
        }

        public void RegistrationAdminAgentGui(string name, string email, string password, string buttonName)
        {
            var userRole = ScenarioDictionary.Get<string>(Constants.UserRole).ToLower();
        }

        public void LocalAuthorizationGui(EntityRole role, string userNumber)
        {
            switch (role)
            {
                case EntityRole.Admin:
                    Admin admin;

                    if (ScenarioDictionary.TryGetValue<Dictionary<string, object>>(Context.CurrentSuperAdmin, out var admins) && admins.Count > 0)
                    {
                        admin = (Admin)admins.First(pair => pair.Key.Equals(userNumber)).Value;

                        Logger.Info($"Admin with name: '{admin.Name}' was got from dictionary '{Context.ScenarioAdmins}' as '{userNumber}'\n");
                    }
                    else
                    {
                        admin = UseEntity.LockEntityInDb<Admin>(role);
                        ScenarioDictionary.AddKeyAndValueToExistDictionary(Context.ScenarioAdmins, userNumber, admin);

                        Logger.Info($"Admin with name: '{admin.Name}' is picked in local DB up and saved in dictionary '{Context.ScenarioAdmins}' as '{userNumber}'\n");
                    }

                    ScenarioDictionary.Add(Context.CurrentSuperAdmin, admin);
                    break;
            }
        }

        public void RegistrationWithApi(string name, string email, string password)
            => ScenarioDictionary.Add("Status_code", BackEndRequestsMethods.RegistrationOfEntities(new Dictionary<string, dynamic>
            {
              {"name", name },
              {"password", password },
              {"email", email },
            }).StatusCode);
    }
}