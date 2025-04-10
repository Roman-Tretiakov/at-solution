@JN @MenoraTrading @ContactMenegment @MEN-18 @EditingCompany
Feature: Editing Company
    As an authorized user of Menora-Trading system
    I want to edit company contact details
    So that I can maintain accurate and up-to-date information for business partners

@p1 @positive @smoke
Scenario: Successfully edit existing company contact
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Edit Contact page for an existing company contact
	When I change the company's name from "Old Name" to "New Name"
	And I click the "Save Changes" button
	Then The contact's name should be updated to "New Name" in the database
	And A success message indicating successful update should be displayed

@p1 @negative
Scenario: Attempt to save a company contact without a name
	Given I am logged in as an authorized user
	And I navigate to the Contact Management page
	And I select a company contact from the contact list
	When I clear the company's name field
	And I attempt to save the changes
	Then I should see an error message "Company name is required"

@p2 @positive
Scenario: Successfully edit multiple fields of a company contact
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Edit Contact page for an existing company contact
	When I change the company's name from "Old Name" to "New Name"
	And I change the company's email address from "old@email.com" to "new@email.com"
	And I change the company's phone number from "+1234567890" to "+0987654321"
	And I click the "Save Changes" button
	Then All edited fields should be updated correctly in the database
	And A success message indicating successful update should be displayed

@p2 @negative
Scenario: Attempt to enter an invalid phone number format
	Given I am logged in as an authorized user
	And I navigate to the Contact Management page
	And I select a company contact from the contact list
	When I edit the company's phone number to "invalid_number"
	And I attempt to save the changes
	Then I should see an error message "Invalid phone number format"

@p3 @positive
Scenario: Cancel editing without saving changes
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Edit Contact page for an existing company contact
	When I make some changes but then click the "Cancel" button
	Then No changes should be saved to the database
	And I should be redirected back to the contact list page

@p1 @negative
Scenario: Attempt to save empty required field
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Edit Contact page for an existing company contact
	When I clear the required field "Company Name" and leave it blank
	And I click the "Save Changes" button
	Then An error message indicating the required field cannot be empty should be displayed
	And The changes should not be saved to the database

@p2 @negative
Scenario: Attempt to save invalid email format
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Edit Contact page for an existing company contact
	When I enter an invalid email address "invalid_email" in the "Email Address" field
	And I click the "Save Changes" button
	Then An error message indicating the email format is incorrect should be displayed
	And The changes should not be saved to the database

@p3 @negative
Scenario: Attempt to save duplicate company name
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Edit Contact page for an existing company contact
	When I change the company's name to an already existing name in the system
	And I click the "Save Changes" button
	Then An error message indicating the company name must be unique should be displayed
	And The changes should not be saved to the database

@p3 @negative
Scenario: Attempt to edit contact without authorization
	Given I am not logged into the Menora-Trading system
	When I try to access the Edit Contact page for any company contact
	Then I should be redirected to the login page
	And An error message indicating unauthorized access should be displayed

@p3 @negative
Scenario: Attempt to edit non-existing contact
	Given I am logged into the Menora-Trading system as an admin
	When I try to navigate to the Edit Contact page for a non-existing company contact
	Then An error message indicating the contact does not exist should be displayed
	And I should remain on the previous page

@p3 @negative
Scenario: Maximum length exceeded for a text field
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Edit Contact page for an existing company contact
	When I enter a company name longer than the maximum allowed length (e.g., 256 characters)
	And I click the "Save Changes" button
	Then An error message indicating the maximum length has been exceeded should be displayed
	And The changes should not be saved to the database

@p3 @negative
Scenario: Special characters in input fields
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Edit Contact page for an existing company contact
	When I enter special characters like "<script>" in the "Company Name" field
	And I click the "Save Changes" button
	Then An error message indicating invalid characters should be displayed
	And The changes should not be saved to the database

@p3 @positive
Scenario: Editing while another user is also editing the same contact
	Given I am logged into the Menora-Trading system as an admin
	And Another user is currently editing the same company contact
	When I attempt to save my changes
	Then A warning message indicating the contact is being edited by another user should be displayed
	And My changes should not overwrite the other user's changes until they are completed

@p3 @positive
Scenario: Timeout during editing session
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Edit Contact page for an existing company contact
	When I stay idle on the page for more than the session timeout period
	And I attempt to save my changes
	Then I should be prompted to reauthenticate due to session expiration
	And The changes should not be saved until successful reauthentication
