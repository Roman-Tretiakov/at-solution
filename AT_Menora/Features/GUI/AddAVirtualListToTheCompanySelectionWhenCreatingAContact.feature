@JN @MenoraTrading @ContactMenegment @MEN-163 @AddAVirtualListToTheCompanySelectionWhenCreatingAContact
Feature: Add a virtual list to the company selection when creating a contact

A short summary of the feature

@p1 @positive @smoke@p1 @positive @smoke
Scenario: When admin create new contact he can use list of existing companies 
	Given Some existing company in the system
	And Admin is authorized in the system
	When Admin creates new contact
	Then List of existing companies is displayed in virtual list in Company for contact drop down
