using OpenQA.Selenium;
using static AT_Menora.HelperProject.SeleniumWrapper;
namespace AT_Menora.POM
{
    public static class LoginPage
    {
        private const string path = @"/auth/login";

        #region Locators

        private static readonly By loginButton = By.CssSelector("button[class]");

        #endregion

        public static bool IsLoginPageOpened() 
            => IsOpenPage(path);

        public static void Auth0Login() =>
            FindElement(loginButton).Click();
    }
}
