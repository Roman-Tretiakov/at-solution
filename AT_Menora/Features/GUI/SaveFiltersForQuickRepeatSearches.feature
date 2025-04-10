@JN @MenoraTrading @ContactMenegment @MEN-21 @SaveFiltersForQuickRepeatSearches
Feature: Save filters for quick repeat searches

As an authorized user of Menora-Trading system
  I want to save and apply filters to quickly search through company data
  So that I can efficiently manage and find relevant companies

@p1 @positive @smoke
Scenario: Successfully saving a filter
	Given I am logged into the Menora-Trading system as an admin
	And I navigate to the Companies table
	When I apply filters to the table:
		| Company name | contains | Test Company |
		| Region       | equals   | Kyiv         |
	And I click on the "Save Filter" button
	Then the filter should be saved successfully
	And the saved filter should appear in the "Saved Filters" dropdown menu

@p1 @positive
Scenario: Applying a previously saved filter
	Given I have already saved a filter with the following criteria:
		| Company name | contains | Example Inc. |
		| Region       | equals   | Lviv         |
	And I navigate to the Companies table
	When I select the saved filter from the "Saved Filters" dropdown menu
	Then The table should display only companies matching the filter criteria
	And The applied filter criteria should be visible in the filter section

@p1 @positive
Scenario: Editing a saved filter
	Given I have already saved a filter with the following criteria:
		| Company name | contains | Old Name |
		| Region       | equals   | Kyiv     |
	And I navigate to the Companies table
	When I select the saved filter from the "Saved Filters" dropdown menu
	And I change the filter criteria to:
		| Company name | contains | New Name |
		| Region       | equals   | Lviv     |
	And I click on the "Update Filter" button
	Then The filter should be updated successfully
	And The updated filter should appear in the "Saved Filters" dropdown menu

@p1 @positive
Scenario: Deleting a saved filter
	Given I have already saved a filter with the following criteria:
		| Company name | contains | Example Ltd. |
		| Region       | equals   | Ternopil     |
	And I navigate to the Companies table
	When I select the saved filter from the "Saved Filters" dropdown menu
	And I click on the "Delete Filter" button
	Then The filter should be deleted successfully
	And The deleted filter should no longer appear in the "Saved Filters" dropdown menu

@p2 @negative
Scenario: Attempting to save a filter without any criteria
	Given I am logged into the Menora-Trading system as an admin
	And I navigate to the Companies table
	When I click on the "Save Filter" button without applying any filters
	Then An error message should be displayed: "Please apply at least one filter criterion before saving."

@p2 @negative
Scenario: Attempting to edit a non-existing filter
	Given I have not saved any filters
	And I navigate to the Companies table
	When I try to edit a filter that does not exist
	Then An error message should be displayed: "The selected filter does not exist. Please choose an existing filter to edit."

@p2 @negative
Scenario: Attempting to delete a non-existing filter
	Given I have not saved any filters
	And I navigate to the Companies table
	When I try to delete a filter that does not exist
	Then An error message should be displayed: "The selected filter does not exist. Please choose an existing filter to delete."

@p2 @negative
Scenario: Attempting to apply a filter with invalid criteria
	Given I have already saved a filter with the following criteria:
		| Company name | contains | Invalid Criteria   |
		| Region       | equals   | Nonexistent Region |
	And I navigate to the Companies table
	When I select the saved filter from the "Saved Filters" dropdown menu
	Then An error message should be displayed: "Invalid filter criteria. Please check your input and try again."
