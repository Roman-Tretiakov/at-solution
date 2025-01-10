namespace AT_Menora.Core.Constants
{
    public static class Context
    {
        public const string TempMailBox = "tempMailBox"; 
        public const string UnreadMails = "unreadMails";
        public const string WebDriver = "webDriver";
        public const string SuperAdminAccessToken = "superAdminAccessToken";
        public static string BrandAdminAccessToken = "brandAdminAccessToken";

        public const string CountMessages = "countMessages";
        public const string LastUserMessage = "lastUserMessage";
        public const string LastClientMessage = "lastClientMessage";
        public const string LastAgentMessage = "lastAgentMessage";
        public const string CountUserFiles = "countUserFiles";

        #region WorkWithEntities

        public const string CurrentSuperAdmin = "currentSuperAdmin";
        public const string CurrentBrandAdmin = "currentBrandAdmin";
        public const string CurrentAgent = "currentAgent";
        public const string CurrentClient = "currentClient";
        public const string CurrentWebUIClient = "currentWebUIClient";
        public const string CurrentChannel = "currentChannel";
        public const string CurrentGroup = "currentGroup";
        public const string CurrentDialogId = "currentDialogId";

        #endregion

        #region WorkWithScenarioDictionary

        public const string ScenarioAgents = "scenarioAgents";
        public const string ScenarioAdmins = "scenarioAdmins";
        public const string ScenarioClients = "scenarioClients";
        public const string ScenarioGroups = "scenarioGroups";
        public const string ScenarioChannels = "scenarioChannels";
        public const string AreThereScenarioActiveDialogs = "AreThereScenarioActiveDialogs";

        public const string CurrentAgentMessage = "currentAgentMessage";
        public const string CurrentUsefulPhrases = "currentUsefulPhrases";
        public const string CurrentUsefulLinks = "currentUsefulLinks";

        #endregion

        #region Miscellaneous

        public const string List = "itemList";
        public const string NewDialogCounterValue = "newDialogCounterValue";
        public const string ActiveDialogCounterValue = "activeDialogCounterValue";
        public const string AssignedDialogCounterValue = "assignedDialogCounterValue";
        public const string ClientMessagesTimes = "clientMessageTimes";
        public const string AgentMessagesTimes = "agentMessageTimes";
        public const string DialogMessages = "dialogMessages";
        public const string CurrentSystemLanguage = "currentSystemLanguage";

        #endregion

        #region WorkWithApiRequests

        public const string CurrentResponse = "currentResponse";

        #endregion
    }
}