using OpenQA.Selenium;
using static AT_Menora.HelperProject.SeleniumWrapper;

namespace AT_Menora.POM.ContactsPage
{
    public static class UploadFilesModalWindow
    {
        private const string UploadButtonName = "upload"; 

        public static void UploadFile(string path)
        {
            FindElement(UploadFilesModalWindowL.UploadInputField).Click();
            Thread.Sleep(2500);
            SendKeys.SendWait(path);
            SendKeys.SendWait("{ENTER}");

            FindElementsByJs(UploadFilesModalWindowL.UploadButton).First(b => b.Text.ToLower().Equals(UploadButtonName)).Click();
        }
    }

    public class UploadFilesModalWindowL
    {
        public static readonly By ModalWindowL = By.CssSelector("div[role='dialog']");
        public static readonly By UploadInputField = By.CssSelector("div[role='dialog'] div[class^='MuiStack']");
        public static readonly By UploadButton = By.CssSelector("div[role='dialog'] button[class]");
    }
}
