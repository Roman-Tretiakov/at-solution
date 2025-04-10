@JN @MenoraTrading @Integration @StatusChanging
Feature: Status changing

A short summary of the feature

@p1 @positive @smoke
Scenario Outline: Changing status to Ready to agent
	Given Active dialog between bot and client
	When <case>
	Then Bot sends a message about connecting the client with a manager
	And Bot changes status of the contact to Ready to agent
	And Bot sends a confirmation message that the manager will contact the client shortly
Examples:
	| case                                                                                   |
	| The client is ready to cell grain                                                      |
	| The client wants to talk with a manager                                                |
	| The client is trying to negotiate a higher price at which he wants to sell his product |
	| The client offers delivery terms that differ from the standard CPT                     |
	| The client suggests contacting later                                                   |