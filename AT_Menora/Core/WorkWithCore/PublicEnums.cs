namespace AT_Menora.Core.WorkWithCore
{
    public enum Lang
    {
        En, Ar, De, Es, Fr, It, Ko, Pl, Pt, Ru, Ua, Vi, Ch, He, In, Hu, Du, Ja
    }

    public enum OperationType
    {
        Increase, Decrease
    }

    public enum DataRequestType
    {
        byFirstMatch = 1,
        all
    }

    public enum PageElementSettings
    {
        Clickability = 1,
        Visibility = 2
    }

    public enum ItemType
    {
        WebElement = 1,
        ValueOfAttribute,
        Text
    }

    public enum StorageType
    {
        localStorage = 1,
        sessionStorage
    }

    public enum VisibilityType
    {
        Visibile = 1,
        Invisible
    }

    public enum Locations
    {
        RightSidebar, Settings, Conversations, Chat, TakeABreak, Notifications, MyProfile, Logout, GroupChat
    }

    public enum SubLocations
    {
        LeftSidebar, Settings, AllGroupChat, ChatPreferences, Appearance, Shortcuts, Profile, Notifications, Language,
        All, New, Active, Assigned, Finished, Header, Footer, Details, ModalWindow, ProfileModalWindow, ConfirmModalWindow, Chat
    }
}

