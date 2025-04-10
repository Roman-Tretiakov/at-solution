@JN @MenoraTrading @ContactMenegment @MEN-23 @ViewDetailedContactInformation
Feature: View detailed contact information

  As an authorized user of the Menora-Trading system
  I want to view detailed information about a contact in a modal window
  So that I can quickly access and review contact details on the Contacts page

@p1 @positive @smoke
Scenario: Successfully open detailed contact information
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Contacts page
	When I click on a specific contact in the Contacts table
	Then The detailed contact information should be displayed in a modal window
	And The detailed information should match the stored data for that contact

@p2 @positive
Scenario: Verify detailed information includes all necessary fields
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Contacts page
	When I click on a specific contact in the Contacts table
	Then The detailed contact information should be displayed in a modal window
	And The detailed information should include all expected fields (e.g., Company Name, EDRPOU Code, Enterprise Name, Director, Mobile Phone, Additional Notes)

@p3 @positive
Scenario: Navigate through multiple contacts
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Contacts page
	When I click on a specific contact in the Contacts table
	And I click the "Next" or "Previous" buttons in the modal window
	Then The detailed information for the next or previous contact should be displayed in the modal window
	And The modal window should update to show the new contact's detailed information

@p2 @positive
Scenario: Close detailed contact information modal
	Given A contact's detailed information modal is open
	When I click the close button on the modal
	Then The modal window is closed

@p3 @positive
Scenario: View detailed information for a contact with missing data
	Given I am on the Contacts page
	When I click on a contact with missing phone number
	Then The modal displays "Phone number: Not available"

@p3 @negative
Scenario: Invalid data in detailed information
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Contacts page
	When I click on a specific contact in the Contacts table
	And The detailed information contains invalid data (e.g., invalid EDRPOU code)
	Then An error message indicating invalid data should be displayed
	And The detailed information should not be displayed in the modal window

@p3 @positive
Scenario: Timeout during viewing detailed information
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Contacts page
	When I click on a specific contact in the Contacts table
	And I stay idle on the page for more than the session timeout period
	And I attempt to view detailed information
	Then I should be prompted to reauthenticate due to session expiration
	And The detailed information should not be displayed until successful reauthentication

@p3 @positive
Scenario: Incomplete detailed information for a contact
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Contacts page
	When I click on a specific contact in the Contacts table
	And The detailed information is incomplete (e.g., missing company name)
	Then An error message indicating incomplete detailed information should be displayed
	And The detailed information should not be displayed in the modal window

@p3 @negative
Scenario: Attempt to interact with the page while modal is open
	Given A contact's detailed information modal is open
	When I try to interact with elements on the Contacts page
	Then The page is unresponsive until the modal is closed