@JN @MenoraTrading @ContactMenegment @MEN-16 @DisplayContactListTable
Feature: Display Contact List (Table)
    As an authorized user of Menora-Trading system
    I want to view a list of partner contacts in a table
    So that I can quickly browse and manage relevant information

Background:
	Given User Admin 1 has authorized using 'auth0' account (Gui)

@p1 @positive @smoke @Automated
Scenario: Successful creating of a new contact
	Given Contacts page is opened (Gui)
	When I create a new contact with 'unique name' (Gui)
	Then The contact 'used unique name' is displayed (Gui)

@p1 @positive @smoke @Automated
Scenario: Successful loading of contact list
	Given Contacts page is opened (Gui)
	And Contact list is empty (Gui)
	When I upload contacts from file (Gui)
	#And I reload page (Gui)
	Then The contact list is displayed (Gui)

@p2 @positive
Scenario: Display contact list with search filter applied
	Given I am logged in as an authorized user
	And I navigate to the Contacts page
	When I apply a search filter for contacts with "Company A"
	Then The table should only display contacts from "Company A"

@p2 @positive
Scenario: Sorting contact list by column
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Contacts page
	When I click on a column header (e.g., "Name")
	Then The contact list should be sorted by the selected column
	And The sorting direction indicator (ascending/descending) should be visible

@p3 @positive
Scenario: Pagination of contact list
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Contacts page
	When I navigate to the next page of results
	Then The subsequent page of partner contacts should be loaded
	And The pagination controls should indicate the current page and total pages

@p1 @negative
Scenario: Unauthorized user attempts to view contact list
	Given I am not logged into the Menora-Trading system
	When I try to access the Contacts page
	Then I should be redirected to the login page
	And An error message indicating unauthorized access should be displayed

@p2 @negative
Scenario: No contacts available to display
	Given I am logged into the Menora-Trading system as an admin
	And There are no partner contacts in the system
	When I navigate to the Contacts page
	Then A message indicating "No contacts found" should be displayed
	And The table should be empty

@p3 @negative
Scenario: Failed to load contact list due to server error
	Given I am logged into the Menora-Trading system as an admin
	And There is a temporary server error
	When I navigate to the Contacts page
	Then An error message indicating the failure to load contacts should be displayed
	And A retry button or link should be provided

@p3 @positive
Scenario: Slow loading of large contact list
	Given I am logged into the Menora-Trading system as an admin
	And There is a large number of partner contacts in the system
	When I navigate to the Contacts page
	Then A loading indicator should be displayed
	And The contact list should gradually appear as data is fetched

@p3 @positive
Scenario: Customized view preferences persist across sessions
	Given I am logged into the Menora-Trading system as an admin
	And I have previously customized the table view (e.g., hidden certain columns)
	When I log out and log back in
	Then The customized view preferences should be retained
	And The contact list should be displayed according to the saved preferences

@p3 @positive
Scenario: Handling of long text in table cells
	Given I am logged into the Menora-Trading system as an admin
	And Some partner contacts have lengthy notes or descriptions
	When I view the contact list
	Then Long texts should be truncated with an ellipsis ("...")
	And A tooltip or expandable feature should reveal the full text upon hover or click
