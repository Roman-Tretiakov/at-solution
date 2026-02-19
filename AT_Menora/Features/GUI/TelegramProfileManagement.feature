@JN @SalesOutreach @TelegramProfileManagement @SO-33
Feature: Telegram Profile Management via Admin Interface
       As a system administrator
       I want to manage Telegram account profile data directly from the Sim-cards settings page
       So that I can keep Telegram profiles updated without accessing Telegram directly

@p1 @positive @smoke
Scenario: Access Telegram profile management from SIM card settings
	Given User is on sim-cards settings page
	And SIM card has "AUTHENTICATED" status
	When User clicks on gear icon near AUTHENTICATED status
	Then "Telegram Profile" modal opens
	And Modal title displays "Manage profile information and photos for this Telegram account"

@p1 @positive
Scenario: Sync profile data from Telegram for first time
	Given User opens Telegram Profile modal for unsynced SIM card
	Then Modal displays "Profile not synced yet" message
	And Shows button "Click the button below to fetch profile data from Telegram"
	When User clicks "Sync from Telegram" button
	Then System fetches current profile data from Telegram API
	And Profile information populates with data from Telegram:
	| Field      | Value            |
	| First name | Милана           |
	| Last name  | (empty or value) |
	| About      | Милана           |
	| Username   | (if available)   |
	| Birthday   | (if available)   |
	And Last synced timestamp shows current time

@p1 @positive
Scenario: Update profile first name and save changes
	Given Telegram Profile modal is open and synced
	When User modifies First name field to "Анна"
	And Clicks "Save changes" button
	Then System sends update request to Telegram API
	And Profile name in Telegram account updates to "Анна"
	And Success message "Profile updated successfully" appears
	And Last synced timestamp updates

@p2 @positive
Scenario: Update profile about/bio information
	Given Telegram Profile modal is open and synced
	When User modifies About field to "Новое описание профиля"
	And Clicks "Save changes"
	Then System updates About information in Telegram
	And Changes are reflected in Telegram account
	And UI shows updated About text

@p3 @positive
Scenario: Upload new profile photo (avatar)
	Given Telegram Profile modal is open and synced
	When User clicks "Upload photo" button
	And Selects valid image file (JPEG, PNG, ≤ 5MB)
	Then System uploads and processes the image
	And Sends photo update request to Telegram API
	And New avatar appears in the profile photo section
	And Telegram account shows new profile photo

@p2 @negative
Scenario: Upload invalid image file format
	Given Telegram Profile modal is open and synced
	When User attempts to upload file with invalid format (e.g., GIF, PDF)
	Then System validates file type
	And Shows error message "Invalid file format. Please upload JPEG or PNG"
	And Image is not uploaded to Telegram
	And Profile photo remains unchanged

@p3 @positive
Scenario: Update emoji status for Telegram Premium accounts
	Given Telegram account has Premium subscription
	And Telegram Profile modal is open
	When User clicks "Select emoji status..." dropdown
	And Selects an emoji from available options
	And Saves changes
	Then Emoji status appears next to name in Telegram
	And UI reflects selected emoji

@p2 @positive
Scenario: Update birthday with Telegram limitation awareness
	Given Telegram Profile modal is open
	When User attempts to update birthday
	Then UI displays warning "Can only be changed once every 7 days (Telegram limitation)"
	And Day, Month, Year selectors are available
	When User selects valid date and saves
	Then System respects Telegram's limitation
	And Shows appropriate message if within 7-day cooldown

@p3 @positive
Scenario: Cancel changes without saving
	Given User has modified profile fields
	When User clicks "Cancel" button
	Then Modal closes without saving changes
	And Telegram account profile remains unchanged

@p1 @positive
Scenario: Sync profile again to refresh data
	Given Profile was previously synced at 12:52 PM
	When User clicks "Sync profile from Telegram" button
	Then System fetches latest profile data from Telegram
	And Updates any fields that changed outside the system
	And Last synced timestamp updates to current time

@p2 @negative
Scenario: Handle Telegram API errors during save
	Given User attempts to save profile changes
	When Telegram API returns error (e.g., rate limit, authorization)
	Then System displays appropriate error message
	And Changes are not applied to profile
	And User can retry or cancel

@p3 @positive
Scenario: Update username field (if available)
	Given Telegram account has username available
	When User modifies Username field
	And Saves changes
	Then System validates username availability through Telegram API
	And Updates username if valid and available
	And Shows success or appropriate error message

@p2 @positive
Scenario: Clear optional fields (Last name, About)
	Given Profile has values in optional fields
	When User clears these fields and saves
	Then System updates Telegram profile with empty values
	And Fields appear empty in UI after successful save
	And Telegram reflects cleared fields

@p3 @positive
Scenario: Maintain profile data integrity after failed save
	Given User modified multiple profile fields
	When Save operation fails due to network error
	Then All modified fields retain entered values in UI
	And User can attempt to save again
	And No partial updates occur in Telegram

@p1 @positive
Scenario: View current profile data on Sim-cards settings
	Given SIM card has synced Telegram profile
	When Viewing Account overview section
	Then Basic profile information is visible:
	| Field               | Displayed |
	| Name                | Yes       |
	| Purpose             | Yes       |
	| API credentials     | Yes       |
	| Flood status        | Yes       |
	| Proxy enabled       | Yes       |
	| Conversations today | Yes       |