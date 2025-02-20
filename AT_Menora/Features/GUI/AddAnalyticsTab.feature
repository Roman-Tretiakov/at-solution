@JN @MenoraTrading @Analytics @MEN-186 @AddAnalyticsTab
Feature: Add Analytics tab

A short summary of the feature

@p1 @positive @smoke
Scenario: Analytics tab is added to admin panel
	Given Admin is authorized in the system
	Then Analytics tab is displayed on tab list area

@p1 @positive @smoke
Scenario: Analytics tab displays statistics by contact status
	Given Admin is authorized in the system
	When Analytics tab is opened
	Then Analytics tab contains analytics about following contact statuses
	| statuses              |
	| Ready for agent       |
	| Processing            |
	| Took in work          |
	| Messenger defined     |
	| Messenger not defined |
