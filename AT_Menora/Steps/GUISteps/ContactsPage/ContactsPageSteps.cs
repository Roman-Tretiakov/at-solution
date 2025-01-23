using AT_Menora.Implementations.GuiImplement;
using AT_Menora.POM;
using Castle.Core.Internal;
using Shouldly;
using TechTalk.SpecFlow;

namespace AT_Menora.Steps.GUISteps.ContactsPage
{
    [Binding]
    public class ContactsPageSteps
    {
        [Given(@"(.*) page is opened")]
        [When(@"I open (.*) page \(Gui\)")]
        public void WhenIOpenContactsPageGui(string pageName)
        {
           var url = POM_Constans.UrlsDictionary.FirstOrDefault(k => k.Key.Equals(pageName)).Value;
           if (!url.IsNullOrEmpty())
               WorkWithPage.OpenPage(url);
        }

        [Then(@"(?:[Tt]he\s)?(.*) is displayed \(Gui\)")]
        public void ThenTheContactListIsDisplayedGui(WorkWithPage.ElementList element)
        {
            var page = new POM.ContactsPage();
            page.IsElementDisplayed(element).ShouldBeTrue();
        }
    }
}
