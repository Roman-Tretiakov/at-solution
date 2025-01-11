using System;
using TechTalk.SpecFlow;

namespace AT_Menora.Steps.GUISteps
{
    [Binding]
    public class LocalAuth
    {
        private readonly ScenarioContext _scenarioContext;

        public LocalAuth(ScenarioContext scenarioContext)
        {
            _scenarioContext = scenarioContext;
        }

        [Given(@"User (.*) has authorized \(Gui\)")]
        public void GivenUserHasAuthorizedGui(string role)
        {
            _scenarioContext.Pending();
        }
    }
}
