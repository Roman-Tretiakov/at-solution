using OpenQA.Selenium;
using static AT_Menora.HelperProject.SeleniumWrapper;

namespace AT_Menora.POM
{
    public static class Auth0
    {
        public const string path = @".auth0.com/";

        #region Locators

        public static readonly By EmailInput = By.Id("username");
        public static readonly By PasswordInput = By.Id("password");
        public static readonly By ContinueButton = By.CssSelector("button[type='submit']");

        #region AuthorizeApp

        public static readonly By AcceptButton = By.CssSelector("button[value='accept']");

        #endregion

        #endregion

        private static bool IsAuth0PageOpened() 
            => IsOpenPage(path);

        public static void Login(dynamic user)
        {
            if (IsAuth0PageOpened())
            {
                ClearAndSendValue(EmailInput, user.Email);
                ClearAndSendValue(PasswordInput, user.Password);
                FindElement(ContinueButton).Click();
                FindElement(AcceptButton, 20).Click();
            }
        }
    }
}
