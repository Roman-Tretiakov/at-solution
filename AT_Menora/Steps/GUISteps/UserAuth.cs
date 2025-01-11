using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using TechTalk.SpecFlow;

namespace AT_Menora.Steps.GUISteps
{
    [Binding]
    public class UserAuth
    {
        [Given(@"User (.*) has authorized \(Gui\)")]
        public void GivenUserAdminHasAuthorizedGui(string role)
        {
            throw new PendingStepException();
        }

    }
}
