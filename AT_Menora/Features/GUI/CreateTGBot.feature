@JN @MenoraTrading @MEN-178 @CreateTGBot @Manual
Feature: Create TG bot
    As an potential client
    I want to have possibility to contact with the company from my TG account
    So that I can quickly get feedback if I am interested in selling my products

@p1 @positive @smoke
Scenario: Client wrote in TG bot and receives first welcome message  
	Given Client have a Telegram account
	And Chat with the bot is opened
	When The client sent start command to the bot
	Then Message from the bot is received
	And Message from the bot contains text "Менора ТАС Трейд"
	
@p1 @positive @smoke
Scenario Outline: Bot integration with MD LLM   
	Given Active dialog with the bot
	When The client sent a message to the bot about <request_subject> 
	Then The bot send a message to the client about <response_subject>
	Examples: 
	| request_subject                     | response_subject                                  |
	| request for quotations for products | quotations with prices for the requested products |
	| deferred demand                     | specifying the date to contact the manager        |
	| refusal to cooperate                | end of dialogue                                   |

@p1 @positive @smoke
Scenario: Lead was created just as client answered TG bot
	Given Lead tab is displayed in admin panel
	And Client started dialog with the bot
	And Bot welcome message is received
	When Client sent first message
	Then Lead is created in the system
	And Data of the lead is shown on Lead tab in admin panel 

@p1 @positive @smoke
Scenario Outline: Lead stays contact when successful status is applied
	Given Active successful dialog with the bot
	And Contact tab is not contained data of the lead
	When Bot send <status> lead status to the system
	Then Contact by lead data is created in the system
	And Contact tab is contained data of the lead with <status> lead status
	And Lead status changed to <status> in Leads tab 
	Examples: 
	| status          |
	| Interested      |
	| Ready for agent |