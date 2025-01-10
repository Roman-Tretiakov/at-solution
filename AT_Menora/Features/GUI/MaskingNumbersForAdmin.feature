@JN @MenoraTrading @ContactMenegment @MEN-94 @MaskingNumbersForAdmin
Feature: Masking numbers for admin
  As an authorized user of Menora-Trading system
  I want to mask the last four digits of phone numbers in the Contacts table
  So that sensitive information remains hidden but accessible when needed

@p1 @positive @smoke
Scenario: Viewing masked phone numbers in the Contacts table
	Given I am logged into the Menora-Trading system as an admin
	And I navigate to the Contacts table
	When I look at the "Phone" column
	Then I should see the last four digits of each phone number replaced with asterisks (*)
	And the rest of the phone number should be visible

@p1 @positive
Scenario: Verifying that phone numbers are not editable
	Given I am logged into the Menora-Trading system as an admin
	And I navigate to the Contacts table
	When I try to edit any field in the "Phone" column
	Then I should not be able to make any changes to the phone number
	And an informative tooltip should appear: "Editing phone numbers is disabled for security reasons."

@p1 @positive
Scenario: Exporting masked phone numbers
	Given I am logged into the Menora-Trading system as an admin
	And I navigate to the Contacts table
	When I export the contacts to a CSV file
	Then the exported file should contain the same masked phone numbers as seen in the table
	And the rest of the contact information should be intact

@p2 @negative
Scenario: Attempting to edit a masked phone number
	Given I am logged into the Menora-Trading system as an admin
	And I navigate to the Contacts table
	When I try to edit a phone number in the "Phone" column
	Then I should receive an error message: "Editing phone numbers is restricted."
	And the phone number should remain unchanged

@p2 @negative
Scenario: Attempting to copy a masked phone number
	Given I am logged into the Menora-Trading system as an admin
	And I navigate to the Contacts table
	When I try to copy a phone number from the "Phone" column
	Then I should receive a notification: "Copying phone numbers is restricted for security reasons."
	And the copied text should be blank or contain only the masked portion of the phone number

@p2 @negative
Scenario: Attempting to view unmasked phone numbers without proper permissions
	Given I am logged into the Menora-Trading system as a regular user
	And I navigate to the Contacts table
	When I look at the "Phone" column
	Then I should see fully masked phone numbers (e.g., **********1234)
	And an informative message should appear: "Full phone numbers are only available to administrators."