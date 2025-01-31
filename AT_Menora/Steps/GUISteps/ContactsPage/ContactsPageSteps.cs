using AT_Menora.Implementations.GuiImplement;
using AT_Menora.POM;
using AT_Menora.POM.ContactsPage;
using Castle.Core.Internal;
using Shouldly;
using TechTalk.SpecFlow;
using static AT_Menora.POM.ContactsPage.ContactsPage;

namespace AT_Menora.Steps.GUISteps.ContactsPage
{
    [Binding]
    public class ContactsPageSteps
    {
        [Given(@"(.*) page is opened \(Gui\)")]
        [When(@"I open (.*) page \(Gui\)")]
        public void WhenIOpenContactsPageGui(string pageName)
        {
            var url = POM_Constans.UrlsDictionary.FirstOrDefault(k => k.Key.Equals(pageName)).Value;
            if (!url.IsNullOrEmpty())
                WorkWithPage.OpenPage(url);
        }

        [Given(@"Contact list is ((?:not )?empty) \(Gui\)")]
        public void GivenContactListIsEmptyGui(string not)
        {
            var isEmpty = !not.Contains("not");

            if (IsTableContainsData() == isEmpty)
            {
                if (isEmpty)
                    DeleteAllContacts();
                else 
                    CreateContact();
            }
        }

        [When(@"I upload contacts from file \(Gui\)")]
        public void WhenIUploadContactsFromFileGui()
        {
            UploadExcelFile();
        }

        [When(@"I create a new contact(?: with '(.*)')? \(Gui\)")]
        public void WhenICreateANewContactGui(string name = null)
        {
            CreateContact(name);
        }

        [Then(@"(?:[Tt]he\s)?([a-zA-z]+\s?[a-zA-z]+) '(.*)' is displayed \(Gui\)")]
        public void ThenTheContactIsDisplayedGui(ContactsPageElements element, string name = null)
        {
            IsElementDisplayed(element, name).ShouldBeTrue();
        }

        [Then(@"(?:[Tt]he\s)?([a-zA-z]+\s?[a-zA-z]+) is displayed \(Gui\)")]
        public void ThenTheContactListIsDisplayedGui(ContactsPageElements element)
        {
            IsElementDisplayed(element).ShouldBeTrue();
        }
    }
}
