@JN @MenoraTrading @ContactMenegment @MEN-22 @MassDeletionOfContactsAndOperationsWithThem
Feature: Mass deletion of contacts and operations with them
  As an authorized user of Menora-Trading system
  I want to mass-select and delete multiple contacts (companies) from the Companies table
  So that I can efficiently manage my contact list

@p1 @positive @smoke
Scenario: Successful mass deletion of contacts
	Given I am logged into the Menora-Trading system as an admin
	And I navigate to the Companies table
	When I select several companies by checking their respective checkboxes
	And I click on the "Delete Selected" button
	Then a confirmation popup appears asking if I want to proceed with the deletion
	When I confirm the action
	Then the selected companies should be removed from the table
	And a success message should be displayed: "Selected companies were successfully deleted."

@p1 @positive
Scenario: Canceling mass deletion operation
	Given I am logged into the Menora-Trading system as an admin
	And I navigate to the Companies table
	When I select several companies by checking their respective checkboxes
	And I click on the "Delete Selected" button
	Then a confirmation popup appears asking if I want to proceed with the deletion
	When I cancel the action
	Then the selected companies should remain in the table
	And no changes should be made to the contact list

@p1 @positive
Scenario: Mass selection and unselection of all contacts
	Given I am logged into the Menora-Trading system as an admin
	And I navigate to the Companies table
	When I click on the checkbox in the header row to select all companies
	Then all companies in the current view should be selected
	And the "Delete Selected" button should become active
	When I click on the checkbox in the header row again to deselect all companies
	Then all companies in the current view should be deselected
	And the "Delete Selected" button should become inactive

@p2 @negative
Scenario: Attempting to delete without selecting any contacts
	Given I am logged into the Menora-Trading system as an admin
	And I navigate to the Companies table
	When I click on the "Delete Selected" button without selecting any companies
	Then an error message should be displayed: "No companies are selected. Please select at least one company to delete."

@p2 @negative
Scenario: Attempting to delete while being unauthorized
	Given I am not logged into the Menora-Trading system
	And I navigate to the Companies table
	When I attempt to perform any actions on the table
	Then I should be redirected to the login page
	And an error message should be displayed: "You must log in to perform this action."

@p2 @negative
Scenario: Attempting to delete protected contacts
	Given I am logged into the Menora-Trading system as an admin
	And I navigate to the Companies table
	When I select several protected companies by checking their respective checkboxes
	And I click on the "Delete Selected" button
	Then a warning message should be displayed: "Some of the selected companies are protected and cannot be deleted."
	And the protected companies should remain in the table
	And the non-protected companies should be removed from the table

@p2 @negative
Scenario: Deletion failure due to server error
	Given I am logged into the Menora-Trading system as an admin
	And I navigate to the Companies table
	When I select several companies by checking their respective checkboxes
	And I click on the "Delete Selected" button
	Then a confirmation popup appears asking if I want to proceed with the deletion
	When I confirm the action
	And the server returns an error during the deletion process
	Then an error message should be displayed: "An error occurred while deleting the selected companies. Please try again later."
	And the selected companies should remain in the table

@p3 @positive
Scenario: Mass deletion of a large number of contacts
	Given I am logged into the Menora-Trading system as an admin
	And I navigate to the Companies table
	When I select a large number of companies (e.g., 1000) by checking their respective checkboxes
	And I click on the "Delete Selected" button
	Then a confirmation popup appears asking if I want to proceed with the deletion
	When I confirm the action
	Then a progress bar or loading indicator should be shown during the deletion process
	And after some time, the selected companies should be removed from the table
	And a success message should be displayed: "Selected companies were successfully deleted."