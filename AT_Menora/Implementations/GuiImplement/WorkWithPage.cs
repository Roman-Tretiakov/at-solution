using AT_Menora.Core.WorkWithCore;
using static AT_Menora.HelperProject.SeleniumWrapper;

namespace AT_Menora.Implementations.GuiImplement
{
    public static class WorkWithPage
    {
        public enum ElementList { ContactList, }

        public static void OpenPage(string url)
        {
            var baseUrl = EnvParams.GetDomainUrlByRole(EntityRole.Admin);
            GoToUrl(baseUrl + url);
            WaitForPageUpdated();
        }
    }
}
