using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace AT_Menora.POM
{
    public static class POM_Constans
    {
        public static readonly Dictionary<string, string> UrlsDictionary = new()
        {
            { "Getting Started", "" },
            { "Contacts", "/contacts" },
            { "Prices", "/prices" },
            { "Bot Playground", "/testing/bot-playground" },
            { "Messenger Testing", "/testing/messenger-testing" },
            { "General settings", "/settings/general" },
            { "Sim-cards settings", "/settings/sim-cards" },
            { "Conversation statuses settings", "/settings/conversation-statuses" },
        };
    }
}
