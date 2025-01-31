using OpenQA.Selenium;
using static AT_Menora.HelperProject.SeleniumWrapper;

namespace AT_Menora.POM.ContactsPage
{
    public class CreateContactModalWindow
    {
        private readonly uint Edrpou;
        private readonly string Kved;
        private readonly string BranchName;
        private readonly string FullName;
        private readonly string Position;
        private readonly string PhoneNumder;

        private static IWebElement ContinueButton(byte ind) => FindElementsByJs(CreateContactModalWindowL.SubmitButtons)[ind];

        public CreateContactModalWindow(uint edrpou, string kved, string branchName, string fullName, string position, string phoneNumber)
        {
            if (edrpou.ToString().Length > 6) edrpou = uint.Parse(edrpou.ToString().Remove(6));
            if (string.IsNullOrEmpty(kved)) throw new ArgumentException("KVED не может быть пустым", nameof(kved));
            if (string.IsNullOrEmpty(branchName)) throw new ArgumentException("Название филиала не может быть пустым", nameof(branchName));
            if (string.IsNullOrEmpty(fullName)) throw new ArgumentException("Полное имя не может быть пустым", nameof(fullName));
            if (string.IsNullOrEmpty(position)) throw new ArgumentException("Должность не может быть пустой", nameof(position));
            if (phoneNumber.Length > 12) phoneNumber = phoneNumber.Remove(12);

            Edrpou = edrpou;
            Kved = kved;
            BranchName = branchName;
            FullName = fullName;
            Position = position;
            PhoneNumder = phoneNumber;
        }

        public void CreateNewContact()
        {
            ClearAndSendValue(FindElement(CreateContactModalWindowL.EdrpouInput), Edrpou.ToString());
            ClearAndSendValue(FindElement(CreateContactModalWindowL.KvedInput), Kved);
            ContinueButton(0).Click();
            if (IsElementDisabled(CreateContactModalWindowL.BranchNameInput))
                ClearAndSendValue(FindElement(CreateContactModalWindowL.BranchNameInput), BranchName);
            else
            {
                FindElement(CreateContactModalWindowL.AddBranchButton);
                ClearAndSendValue(FindElement(CreateContactModalWindowL.BranchNameInput), BranchName);
            }
            ContinueButton(1).Click();
            ClearAndSendValue(FindElement(CreateContactModalWindowL.FullNameInput), FullName);
            ClearAndSendValue(FindElement(CreateContactModalWindowL.PositionInput), Position);
            ClearAndSendValue(FindElement(CreateContactModalWindowL.PhoneNumberInput), PhoneNumder);
            ContinueButton(2).Click();
        }
    }

    public static class CreateContactModalWindowL
    {
        public static readonly By ModalWindowL = By.CssSelector("div[role='dialog']");
        public static readonly By EdrpouInput = By.CssSelector("div[role='dialog'] input[name='edrpou']");
        public static readonly By KvedInput = By.CssSelector("div[role='dialog'] input[name='kved']");
        public static readonly By BranchNameInput = By.CssSelector("div[role='dialog'] input[name='regionalBranches.0.name']");
        public static readonly By FullNameInput = By.CssSelector("div[role='dialog'] input[name='fullName']");
        public static readonly By PositionInput = By.CssSelector("div[role='dialog'] input[name='position']");
        public static readonly By PhoneNumberInput = By.CssSelector("div[role='dialog'] input[name='phoneNumbers.0.number']");

        public static readonly By SubmitButtons = By.CssSelector("div[role='dialog'] button[type='submit']");
        public static readonly By AddBranchButton = By.CssSelector("button[aria-label='Add branch']");
    }
}
