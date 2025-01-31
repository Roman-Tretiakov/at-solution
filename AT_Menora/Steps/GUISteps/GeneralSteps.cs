using TechTalk.SpecFlow;
using static AT_Menora.HelperProject.SeleniumWrapper;

namespace AT_Menora.Steps.GUISteps
{
    [Binding]
    public class GeneralSteps
    {
        [When(@"I reload page \(Gui\)")]
        public void WhenIReloadPageGui()
        {
            RefreshPage(false);
        }
    }
}
