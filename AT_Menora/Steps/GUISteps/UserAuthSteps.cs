using AT_Menora.Core.WorkWithCore;
using AT_Menora.POM;
using TechTalk.SpecFlow;

namespace AT_Menora.Steps.GUISteps
{
    [Binding]
    public class UserAuthSteps
    {
        [Given(@"User (.*) has authorized using '(.*)' account \(Gui\)")]
        public void GivenUserHasAuthorizedGui(dynamic obj, AuthProviders accountProvider)
        {
            if (obj != null)
                switch (accountProvider)
                {
                    case AuthProviders.Auth0:
                        if (LoginPage.IsLoginPageOpened())
                            LoginPage.Auth0Login();
                        Thread.Sleep(2000);
                        Auth0.Login(obj);
                        break;

                    case AuthProviders.Local:
                        throw new NotImplementedException(nameof(accountProvider));
                }
            else throw new ArgumentNullException(nameof(obj));
        }
    }
}
