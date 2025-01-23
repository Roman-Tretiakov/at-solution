using AT_Menora.Implementations.GuiImplement;
using OpenQA.Selenium;
using static AT_Menora.HelperProject.SeleniumWrapper;

namespace AT_Menora.POM
{
    public class ContactsPage
    {
        private static readonly List<string> HeaderNames = new() { "messages", "phoneNumbers", "edrpou", "kved" };

        public bool IsElementDisplayed(WorkWithPage.ElementList element)
        {
            var styles = FindElement(ContactsPageL.TableHeaders).GetDomAttribute("style").Split(';');
            var headerStyles = styles
            .Where(style => style.Trim().StartsWith("--header"))
            .Select(style => style.Trim())
            .ToList();

            return headerStyles.TrueForAll(s => HeaderNames.Any(s.Contains));
        }
    }

    public static class ContactsPageL
    {
        public static readonly By TableHeaders = By.CssSelector("table[class]");
    }
}
