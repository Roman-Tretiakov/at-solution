using AT_Menora.Core.Constants;
using AT_Menora.Core.WorkWithCore;
using AT_Menora.HelperProject;
using AT_Menora.Implementations.GuiImplement;
using OpenQA.Selenium;
using static AT_Menora.HelperProject.SeleniumWrapper;

namespace AT_Menora.POM.ContactsPage
{
    public enum ContactsPageElements { Contact, ContactList, Filters, Sort, Import }

    public class ContactsPage
    {
        private static readonly List<string> HeaderNames = new() { "messages", "phoneNumbers", "edrpou", "kved" };

        private const string DeleteButton = "Delete";
        private const string CreateButton = "Create";
        private const string ImportButton = "Import";

        public static bool IsElementDisplayed(ContactsPageElements element, string addArg = null)
        {
            bool isDisplayed = false;

            switch (element)
            {
                case ContactsPageElements.ContactList:
                    isDisplayed = IsTableContainsData();
                    break;

                case ContactsPageElements.Contact:
                    if (addArg == null) throw new ArgumentNullException(nameof(addArg));
                    var collection = FindElements(ContactsPageL.TableRows);
                    isDisplayed = collection.Any(e => e.Text.Contains(addArg));
                    break;

                default:
                    throw new NotImplementedException($"{nameof(element)} is not implemented yet. ");
            }

            return isDisplayed;
        }

        public static bool IsTableContainsData()
        {
            var collection = FindElements(ContactsPageL.TableCells);
            return collection.Count > 1;
        }

        public static void CreateContact(string name = null)
        {
            GetHeaderButtonByName(CreateButton).Click();
            WaitElementInvisible(GeneralLocators.Spinner, 20);

            var edrpou = uint.Parse(SupportMethods.GetUniqueNumberString(6));
            var kved = SupportMethods.GetUniqueString(Lang.En, 10);
            var branch = SupportMethods.GetUniqueString(Lang.En, 10);
            name ??= SupportMethods.GetUniqueString(Lang.En, 6) + DateTimeHelper.GetCurrentDate("ddMMMyyyyHHmmssfff");
            var position = SupportMethods.GetUniqueString(Lang.En, 10);
            var phone = "3809" + SupportMethods.GetUniqueNumberString(8);

            var modalWindow = new CreateContactModalWindow(edrpou, kved, branch, name, position, phone);
            modalWindow.CreateNewContact();
        }

        public static void DeleteAllContacts()
        {
            FindElement(ContactsPageL.TableHeaderCells).Click();
            GetHeaderButtonByName(DeleteButton).Click();
            FindElement(GeneralLocators.DeleteButton).Click();
        }

        public static void UploadExcelFile()
        {
            var path = FileHelper.GetPathToDocumentForUpload(Constants.ContactsFileName);

            GetHeaderButtonByName(ImportButton).Click();
            UploadFilesModalWindow.UploadFile(path);

            FileHelper.RenameFileWithIncrementNumber(path);
        }

        private static IWebElement GetHeaderButtonByName(string name) =>
            FindElementByText(FindElements(ContactsPageL.HeaderButtons), name);
    }

    public static class ContactsPageL
    {
        public static readonly By TableHeaders = By.CssSelector("table[class]");
        public static readonly By HeaderButtons = By.CssSelector("div[class^='flex w-full'] Button");
        public static readonly By TableRows = By.CssSelector("tr[class]");
        public static readonly By TableHeaderCells = By.CssSelector("th[class]");
        public static readonly By TableCells = By.CssSelector("tr[class]>td");
    }
}
