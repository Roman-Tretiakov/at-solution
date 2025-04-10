@JN @MenoraTrading @ContactMenegment @MEN-19 @EditCommentsToCompany
Feature: Edit comments to company
  As an authorized user of the Menora-Trading system
  I want to perform CRUD operations on comments for contacts
  So that I can manage comments effectively on the Contacts page

@p1 @positive @smoke
Scenario: Successfully create a new comment
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Contacts page
	When I click on a specific company in the Contacts table
	And I click the "Add Comment" button in the Comments section
	And I enter a comment in the text box
	And I click the "Save" button
	Then The new comment should be added to the database
	And The Comments section should display the newly added comment

@p2 @positive
Scenario: Successfully read existing comments
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Contacts page
	When I click on a specific company in the Contacts table
	Then The Comments section should display all existing comments associated with that company
	And Each comment should show the author, timestamp, and content

@p3 @positive
Scenario: Successfully update an existing comment
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Contacts page
	When I click on a specific company in the Contacts table
	And I click the "Edit" button next to an existing comment
	And I modify the comment text
	And I click the "Update" button
	Then The modified comment should be saved to the database
	And The Comments section should display the updated comment

@p3 @positive
Scenario: Successfully delete a comment
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Contacts page
	When I click on a specific company in the Contacts table
	And I click the "Delete" button next to a specific comment
	And I confirm the deletion in the confirmation popup
	Then The selected comment should be removed from the database
	And The Comments section should refresh to exclude the deleted comment

@p1 @negative
Scenario: Attempt to add a comment with invalid characters
	Given I am on the Contacts page
	When I try to add a comment with invalid characters "!@#$%^&*()"
	Then I receive an error message "Invalid characters in comment"
	And The comment is not added

@p2 @negative
Scenario: Empty comment text when creating a new comment
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Contacts page
	When I click on a specific company in the Contacts table
	And I click the "Add Comment" button
	And I leave the comment text box empty
	And I click the "Save" button
	Then An error message indicating the comment cannot be empty should be displayed
	And The new comment should not be created

@p2 @negative
Scenario: Attempt to edit a comment to exceed character limit
	Given I have a contact with a comment "Short note"
	When I attempt to edit the comment to exceed 255 characters
	Then I receive an error message "Comment exceeds character limit"
	And The comment remains as "Short note"

@p3 @negative
Scenario: Deleting a comment without proper authorization
	Given I am logged into the Menora-Trading system as a regular user
	And I do not have permission to delete comments
	When I navigate to the Contacts page and attempt to delete a comment
	Then An error message indicating insufficient permissions should be displayed
	And The comment should not be deleted

@p3 @positive
  Scenario: Add multiple comments to a contact
    Given I am on the Contacts page
    When I add multiple comments "First meeting", "Contract signed", "Payment received"
    Then All comments are displayed in the Comments column for that contact

@p3 @positive
Scenario: Concurrent edits leading to conflicts
	Given I am logged into the Menora-Trading system as an admin
	And Another user is currently editing the same comment
	When I attempt to save my changes
	Then A warning message indicating the comment is being edited by another user should be displayed
	And My changes should not overwrite the other user's changes until they are completed

@p3 @positive
Scenario: Timeout during comment editing session
	Given I am logged into the Menora-Trading system as an admin
	And I have started editing a comment
	When I stay idle on the page for more than the session timeout period
	And I attempt to save my changes
	Then I should be prompted to reauthenticate due to session expiration
	And The changes should not be saved until successful reauthentication