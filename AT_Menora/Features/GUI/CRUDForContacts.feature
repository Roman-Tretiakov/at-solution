@JN @MenoraTrading @ContactMenegment @MEN-14 @CRUDForContacts
Feature: CRUD for contacts

As an authorized user of Menora-Trading system
    I want to perform Create, Read, Update, Delete (CRUD) operations on partner contacts
    So that I can maintain accurate and up-to-date contact information

@p1 @positive @smoke
Scenario: Successfully create a new contact
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Contacts page
	When I click the "Add New Contact" button
	And I fill in the required fields (e.g., Name, Email, Phone Number)
	And I click the "Save" button
	Then The new contact should be added to the database
	And The contact list should be refreshed to include the newly added contact

@p1 @positive @smoke
Scenario: Successfully read contact details
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Contacts page
	When I click on a specific contact in the list
	Then The contact details should be displayed in a modal or separate page
	And The details should match the stored information for that contact

@p1 @positive @smoke
Scenario: Successfully update an existing contact
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Contacts page
	When I click on a specific contact to edit
	And I modify one or more fields (e.g., change the phone number)
	And I click the "Update" button
	Then The changes should be saved to the database
	And The contact list should be refreshed to reflect the updated information

@p1 @positive @smoke
Scenario: Successfully delete a contact
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Contacts page
	When I select a specific contact and click the "Delete" button
	And I confirm the deletion in the confirmation popup
	Then The selected contact should be removed from the database
	And The contact list should be refreshed to exclude the deleted contact

@p1 @negative
Scenario: Unauthorized user attempts to create a new contact
	Given I am not logged into the Menora-Trading system
	When I try to access the Contacts page and click the "Add New Contact" button
	Then I should be redirected to the login page
	And An error message indicating unauthorized access should be displayed

@p2 @negative
Scenario: Missing required fields when creating a new contact
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Contacts page
	When I click the "Add New Contact" button
	And I leave one or more required fields empty (e.g., Name)
	And I click the "Save" button
	Then An error message indicating the missing required fields should be displayed
	And The new contact should not be created

@p3 @negative
Scenario: Invalid data when updating a contact
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Contacts page
	When I click on a specific contact to edit
	And I enter invalid data (e.g., an invalid email address)
	And I click the "Update" button
	Then An error message indicating the invalid data should be displayed
	And The changes should not be saved to the database

@p3 @negative
Scenario: Deleting a contact without proper authorization
	Given I am logged into the Menora-Trading system as a regular user
	And I do not have permission to delete contacts
	When I navigate to the Contacts page and attempt to delete a contact
	Then An error message indicating insufficient permissions should be displayed
	And The contact should not be deleted

@p3 @negative
Scenario: Concurrent updates leading to conflicts
	Given I am logged into the Menora-Trading system as an admin
	And Another user is currently editing the same contact
	When I attempt to save my changes
	Then A warning message indicating the contact is being edited by another user should be displayed
	And My changes should not overwrite the other user's changes until they are completed

@p3 @positive
Scenario: Timeout during editing session
	Given I am logged into the Menora-Trading system as an admin
	And I have started editing a contact
	When I stay idle on the page for more than the session timeout period
	And I attempt to save my changes
	Then I should be prompted to reauthenticate due to session expiration
	And The changes should not be saved until successful reauthentication

@p3 @positive
Scenario: Bulk actions on multiple contacts
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Contacts page
	When I select multiple contacts and choose a bulk action (e.g., delete)
	And I confirm the action in the confirmation popup
	Then The selected contacts should be processed accordingly (e.g., deleted)
	And The contact list should be refreshed to reflect the changes
