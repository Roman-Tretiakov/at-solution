@JN @MenoraTrading @ContactMenegment @MEN-173 @SkipContactsWithoutNameDuringUploadingExcelFile
Feature: Skip contacts without name during uploading excel file

A short summary of the feature

@p1 @positive @smoke
Scenario: Contacts with empty Contact_name field don’t upload to Menora system
	Given Excel file with contacts for uploading to system contained empty Contact_name field
	And Admin is authorized in the system
	When Admin uploads data from the excel file 
	Then Contacts with empty Contact_name field are not uploaded to the system
	And Table has no contacts which has empty Contact_name field in the excel file  
