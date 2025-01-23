@JN @MenoraTrading @ContactMenegment @MEN-17 @SearchAndFilterCompany
Feature: Search and filter companies
    As an authorized user of Menora-Trading system
    I want to search and filter companies in the Contacts table
    So that I can quickly find and manage relevant records

Background:
	Given User Admin 1 has authorized using 'auth0' account (Gui)

@p1 @positive @smoke
Scenario: Successful search by company name
	Given Contacts page is opened (Gui)
	When I enter a partial or full company name in the search field
	And I press Enter or click the "Search" button
	Then The Contacts table should display only matching company records
	And The search results should be highlighted or clearly indicated

@p2 @positive
Scenario: Filtering by area and district
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Contacts page
	When I select a specific area (e.g., Kyiv Oblast) and district (e.g., Boryspil) from the filter dropdowns
	And I click the "Apply Filters" button
	Then The Contacts table should display only companies located in the selected area and district
	And The applied filters should be clearly indicated

@p1 @positive
Scenario: Complex multi-criteria filtering
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Contacts page
	When I apply multiple filters simultaneously (e.g., area, district, locality, director's name)
	And I click the "Apply Filters" button
	Then The Contacts table should display only companies matching all the specified criteria
	And The applied filters should be clearly indicated

@p2 @positive
Scenario: Check that user can clear search and filters
	Given User is on the Contacts page
	And User has applied a search and filters
	When User clicks on "Clear all" button
	Then Contacts table displays all contacts without any filters and search applied

@p2 @positive
Scenario: Check sorting functionality on contacts table
	Given User is on the Contacts page
	When User clicks on "Company Name" column header
	Then Contacts table is sorted by company name in ascending order
	And When User clicks on "Company Name" column header again
	Then Contacts table is sorted by company name in descending order

@p3 @negative
Scenario: Check behavior when entering invalid characters in the search bar
	Given User is on the Contacts page
	When User enters "#$%^&*" in the search bar
	Then Contacts table displays a message "Invalid search input"

@p3 @positive
Scenario: Combining search and filtering
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Contacts page
	When I enter a partial company name in the search field
	And I select a specific area and district from the filter dropdowns
	And I click the "Apply Filters" button
	Then The Contacts table should display only matching company records within the selected area and district
	And The combined search and filter criteria should be clearly indicated

@p1 @negative
Scenario: Unauthorized user attempts to search and filter
	Given I am not logged into the Menora-Trading system
	When I try to access the Contacts page and use the search or filter functionality
	Then I should be redirected to the login page
	And An error message indicating unauthorized access should be displayed

@p2 @negative
Scenario: No matches found for search query
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Contacts page
	When I enter a company name that doesn't exist in the database
	And I press Enter or click the "Search" button
	Then A message indicating "No matches found" should be displayed
	And The Contacts table should be empty

@p3 @negative
Scenario: Invalid filter options selected
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Contacts page
	When I select incompatible or nonexistent filter options (e.g., area and district that don't overlap)
	And I click the "Apply Filters" button
	Then A message indicating "Invalid filter combination" should be displayed
	And The Contacts table should remain unchanged

@p3 @positive
Scenario: Partial search with fuzzy matching
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Contacts page
	When I enter a partial company name with typos (e.g., "Exampl Compan")
	And I press Enter or click the "Search" button
	Then The Contacts table should display close matches considering typographical errors
	And The search results should be highlighted or clearly indicated

@p3 @positive
Scenario: Saving and reapplying filters
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Contacts page
	When I apply specific filters and save them for future use
	And I logout and login again
	And I retrieve and apply the saved filters
	Then The Contacts table should display the same filtered results as before
	And The retrieved filters should be clearly indicated
