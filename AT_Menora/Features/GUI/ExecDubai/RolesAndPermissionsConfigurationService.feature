@JN @ExceDubai @RolesAndPermissions @ASK-9340 @RolesAndPermissionsConfigurationService
Feature: [India bot] Roles & permissions configuration service
  
  As an authenticated user
  I want to access only the endpoints permitted for my role
  So that system security is maintained according to my permissions

Background:
	Given the user is authenticated
    
@roles @permissions @global @app
Scenario Outline: Superadmin role access validation for <Permission> without endpoint
	Given the user has "Superadmin" role
	When the Superadmin <Actions>
	Then the action should be <ExpectedResult>
    
Examples:
	| Permission             | Actions                                       | ExpectedResult |
	| all                    | get full access to every secured API endpoint | success        |
	| app:live-notifications | subscribe to the live notification SSE stream | success        |

@roles @permissions @global @app
Scenario Outline: Admin role access validation for <Permission> without endpoint
	Given the user has "Admin" role
	When the Admin <Actions>
	Then the action should be <ExpectedResult>
    
Examples:
	| Permission             | Actions                                       | ExpectedResult           |
	| all                    | get full access to every secured API endpoint | Insufficient permissions |
	| app:live-notifications | subscribe to the live notification SSE stream | Insufficient permissions |

@roles @permissions @global @app
Scenario Outline: User role access validation for <Permission> without endpoint
	Given the user has "User" role
	When the User <Actions>
	Then the action should be <ExpectedResult>
    
Examples:
	| Permission             | Actions                                       | ExpectedResult           |
	| all                    | get full access to every secured API endpoint | Insufficient permissions |
	| app:live-notifications | subscribe to the live notification SSE stream | Insufficient permissions |
  
@roles @permissions @superadmin
Scenario Outline: Superadmin role access validation for <Permission> endpoint
	Given the user has "Superadmin" role
	When the Superadmin <Actions> to "<Endpoint>"
	Then the response should be <ExpectedResult>
    
Examples:
	| Permission                               | Actions                                                  | Endpoint                                                         | ExpectedResult |
	| leads:list                               | get list CRM leads with filters                          | /api/v1/leads                                                    | success        |
	| leads:delete                             | delete an individual lead record                         | /api/v1/leads/{uuid}                                             | success        |
	| contact-conversations:get-messages       | read stored messages for a contact conversation          | /api/v1/conversation/{uuid}                                      | success        |
	| contact-conversations:start              | start a contact conversation session                     | /api/v1/conversation/start                                       | success        |
	| contact-conversations:stop               | stop an active contact conversation session              | /api/v1/conversation/stop                                        | success        |
	| regional-branches:create                 | create a single regional branch                          | /api/v1/regional-branches                                        | success        |
	| regional-branches:create-many            | bulk insert regional branches                            | /api/v1/regional-branches/insert-many                            | success        |
	| companies:list                           | list companies with pagination                           | /api/v1/companies                                                | success        |
	| companies:detail                         | get company details with regional branches               | /api/v1/companies/{uuid}                                         | success        |
	| companies:create                         | create a company record                                  | /api/v1/companies                                                | success        |
	| contact-comments:create                  | add comments to a contact                                | /api/v1/comments-contact                                         | success        |
	| contact-comments:delete-many             | delete multiple contact comments                         | /api/v1/comments-contact/comments-delete                         | success        |
	| contact-comments:update                  | update contact comments in bulk                          | /api/v1/comments-contact/{uuid}                                  | success        |
	| contact-activity:sync-first-message      | sync read-first-message metrics from analytics           | /api/v1/contact-activity/sync-read-first-message                 | success        |
	| contact-activity:sync-analytics          | sync contact activity snapshots from analytics           | /api/v1/contact-activity/sync-from-analytics                     | success        |
	| contacts:list                            | list contacts with filtering                             | /api/v1/contacts                                                 | success        |
	| contacts:create                          | create a contact                                         | /api/v1/contacts                                                 | success        |
	| contacts:create-many                     | bulk-create contacts                                     | /api/v1/contacts/insert-many                                     | success        |
	| contacts:delete-many                     | bulk delete contacts                                     | /api/v1/contacts/delete-many                                     | success        |
	| contacts:show-phone                      | reveal a contact phone number                            | /api/v1/contacts/show-phone                                      | success        |
	| contacts:check-messengers                | check messenger availability for contacts                | /api/v1/contacts/check-messenger-many                            | success        |
	| contacts:transferred-to-agent            | assign a contact to the operator                         | /api/v1/contacts/transferred-to-agent                            | success        |
	| contacts:change-status                   | change contact status via webhook                        | /api/v1/contacts/change-status                                   | success        |
	| contacts:update                          | update contact data                                      | /api/v1/contacts/{uuid}                                          | success        |
	| contacts:delete                          | delete a contact record                                  | /api/v1/contacts/{uuid}                                          | success        |
	| telegram:start-auth-code                 | start Telegram authentication using a code               | /api/v1/telegram/auth/code/start                                 | success        |
	| telegram:complete-auth-code              | complete Telegram code-based authentication              | /api/v1/telegram/auth/code/complete                              | success        |
	| telegram:complete-two-factor             | complete Telegram two-factor authentication              | /api/v1/telegram/auth/two-factor                                 | success        |
	| telegram:start-auth-qr                   | start the Telegram QR authentication flow                | /api/v1/telegram/auth/qr/start/{simCardUuid}                     | success        |
	| telegram:cancel-auth-qr                  | cancel the Telegram QR authentication flow               | /api/v1/telegram/auth/qr/cancel/{simCardUuid}                    | success        |
	| telegram:update-account-type             | update Telegram account type                             | /api/v1/telegram/account-type/{telegramAccountUuid}              | success        |
	| telegram:update-account-status           | update Telegram account status                           | /api/v1/telegram/account-status/{telegramAccountUuid}            | success        |
	| telegram:set-proxy                       | configure a proxy for a Telegram account                 | /api/v1/telegram/proxy/{telegramAccountUuid}                     | success        |
	| telegram:list-proxy-registry             | view proxy assignment registry                           | /api/v1/telegram/proxy/registry                                  | success        |
	| telegram:delete-proxy                    | delete a proxy assignment                                | /api/v1/telegram/proxy/{telegramAccountUuid}                     | success        |
	| telegram:toggle-proxy                    | toggle the active proxy flag                             | /api/v1/telegram/proxy/toggle-active-proxy/{telegramAccountUuid} | success        |
	| telegram:get-proxy-requirement           | read the proxy requirement setting                       | /api/v1/telegram/settings/proxy-requirement                      | success        |
	| telegram:update-proxy-requirement        | update the proxy requirement setting                     | /api/v1/telegram/settings/proxy-requirement                      | success        |
	| telegram:stream-qr-auth                  | stream Telegram QR authentication status updates         | /api/v1/telegram/auth/qr/status/{simCardUuid}                    | success        |
	| telegram:send-test-image                 | send the last group image to an operator for diagnostics | /api/v1/telegram/test-get-last-image-from-group-to-me/{uuid}     | success        |
	| analytics:list-events                    | list analytics events                                    | /api/v1/analytics/analytics-events                               | success        |
	| analytics:list-campaign-targets          | list campaign targets                                    | /api/v1/analytics/campaign-targets                               | success        |
	| analytics:query                          | retrieve a full analytics dataset                        | /api/v1/analytics/get-all-analytics                              | success        |
	| analytics:hourly-timeline                | retrieve hourly analytics timeline data                  | /api/v1/analytics/hourly-timeline                                | success        |
	| analytics:deactivate-orphaned-events     | deactivate analytics records for missing contacts        | /api/v1/analytics/deactivate-orphaned-events                     | success        |
	| analytics:list-orphaned-events           | list orphaned analytics entities                         | /api/v1/analytics/orphaned-contact-events                        | success        |
	| messaging-sandbox:list                   | list messaging sandbox leads                             | /api/v1/messaging-sandbox                                        | success        |
	| messaging-sandbox:detail                 | get messaging sandbox lead details                       | /api/v1/messaging-sandbox/{uuid}                                 | success        |
	| messaging-sandbox:delete                 | delete a messaging sandbox lead                          | /api/v1/messaging-sandbox/{uuid}                                 | success        |
	| messaging-sandbox:start                  | start a sandbox conversation                             | /api/v1/messaging-sandbox/start                                  | success        |
	| messaging-sandbox:trigger                | trigger a sandbox conversation message                   | /api/v1/messaging-sandbox/trigger-message                        | success        |
	| messaging-sandbox:reset                  | reset a sandbox conversation                             | /api/v1/messaging-sandbox/reset                                  | success        |
	| prices:list                              | list price entries                                       | /api/v1/prices                                                   | success        |
	| prices:create                            | create a price entry                                     | /api/v1/prices                                                   | success        |
	| prices:update                            | update a price entry                                     | /api/v1/prices/{uuid}                                            | success        |
	| prices:delete                            | delete a price entry                                     | /api/v1/prices/{uuid}                                            | success        |
	| prices:delete-many                       | bulk delete price entries                                | /api/v1/prices/delete-many                                       | success        |
	| prices:find-public                       | look up public price quotes                              | /api/v1/prices/find-prices                                       | success        |
	| history:conversation-detail              | read history for a specific conversation                 | /api/v1/history/conversations/{conversationId}                   | success        |
	| history:dialog-turns                     | list dialog turns for a conversation                     | /api/v1/history/conversations/{conversationId}/dialog-turns      | success        |
	| history:dialog-messages                  | list messages for a dialog turn                          | /api/v1/history/dialog-turns/{id}/messages                       | success        |
	| history:stream-conversation              | subscribe to conversation SSE events                     | /api/v1/history/events/conversation/{conversationId}             | success        |
	| history:stream-event-type                | subscribe to SSE events by type                          | /api/v1/history/events/type/{eventType}                          | success        |
	| history:list-conversations               | list history conversations                               | /api/v1/history/conversations                                    | success        |
	| history:replay-events                    | replay stored history events                             | /api/v1/history/conversations/{conversationId}/events            | success        |
	| history:restore-conversation             | restore a conversation from event store                  | /api/v1/history/conversations/{conversationId}/restore           | success        |
	| history:analytics-stats                  | retrieve history event store analytics                   | /api/v1/history/analytics/statistics                             | success        |
	| history:conversation-metrics             | read conversation metrics summary                        | /api/v1/history/conversations/{conversationId}/metrics           | success        |
	| history:channel-analytics                | retrieve channel analytics over time                     | /api/v1/history/analytics/channel                                | success        |
	| history:event-metrics                    | inspect history event stream metrics                     | /api/v1/history/events/metrics                                   | success        |
	| history:queue-metrics                    | inspect history queue metrics                            | /api/v1/history/queue/metrics                                    | success        |
	| users:list                               | list application users                                   | /api/v1/users                                                    | success        |
	| users:detail                             | read detailed information about a specific user          | /api/v1/users/{userUuid}                                         | success        |
	| users:create                             | create a new application user                            | /api/v1/users                                                    | success        |
	| users:update                             | update user metadata or access                           | /api/v1/users                                                    | success        |
	| users:delete                             | delete or deactivate a user                              | /api/v1/users                                                    | success        |
	| users:manage-roles                       | assign or revoke user roles within Logto                 | /api/v1/users/scopes/sync                                        | success        |
	| users:migrate                            | trigger Auth0-to-Logto user migration based on email     | /api/v1/users/migrations/auth0-to-logto                          | success        |
	| users:seed-scopes                        | synchronize API scopes with the Logto resource           | /api/v1/users/scopes/sync                                        | success        |
	| system-actions:list                      | list system actions for a user                           | /api/v1/system-action/{uuid}                                     | success        |
	| bulkgate:balance                         | read Bulkgate credit balance                             | /api/v1/bulkgate/balance                                         | success        |
	| bulkgate:send-message                    | send SMS via Bulkgate                                    | /api/v1/bulkgate/send                                            | success        |
	| bulkgate:send-ai-message                 | send AI-generated messages via Bulkgate                  | /api/v1/bulkgate/send-ai                                         | success        |
	| bulkgate:send-template-message           | send template-based messages via Bulkgate                | /api/v1/bulkgate/send-template                                   | success        |
	| bulkgate:price                           | calculate Bulkgate message price                         | /api/v1/bulkgate/price                                           | success        |
	| queue-jobs:list                          | list scheduler queue jobs                                | /api/v1/queue-job                                                | success        |
	| activity-scheduler:list                  | list scheduled activities                                | /api/v1/activity-scheduler                                       | success        |
	| activity-scheduler:list-with-campaigns   | list scheduled activities with campaigns                 | /api/v1/activity-scheduler/with-campaigns                        | success        |
	| activity-scheduler:schedule              | trigger the activity scheduling workflow                 | /api/v1/activity-scheduler/schedule                              | success        |
	| data-files:upload                        | upload files to managed storage                          | /api/v1/data-files                                               | success        |
	| data-files:list                          | list stored files                                        | /api/v1/data-files                                               | success        |
	| data-files:delete                        | delete stored files                                      | /api/v1/data-files/{uuid}                                        | success        |
	| sim-card-balancer:telegram-limits        | read configured Telegram limits                          | /api/v1/sim-cards-load-balancer/telegram-limits                  | success        |
	| sim-card-balancer:best-messaging         | get the best SIM card for messaging                      | /api/v1/sim-cards-load-balancer/best-messaging                   | success        |
	| sim-card-balancer:best-checking          | get the best SIM card for checking workloads             | /api/v1/sim-cards-load-balancer/best-checking                    | success        |
	| sim-card-balancer:can-start-conversation | check if a SIM card can start a conversation             | /api/v1/sim-cards-load-balancer/{uuid}/can-start-conversation    | success        |
	| sim-card-balancer:load-stats             | inspect SIM card load statistics                         | /api/v1/sim-cards-load-balancer/load-statistics                  | success        |
	| sim-card-balancer:mark-flooded           | mark a SIM card as flooded                               | /api/v1/sim-cards-load-balancer/mark-as-flooded                  | success        |
	| sim-card-balancer:mark-recovered         | mark a SIM card as recovered                             | /api/v1/sim-cards-load-balancer/mark-as-recovered                | success        |
	| sim-card-balancer:flooded-accounts       | list flooded Telegram accounts                           | /api/v1/sim-cards-load-balancer/flooded-accounts                 | success        |
	| sim-card-balancer:toggle-not-use         | toggle the notUseNewConversation flag                    | /api/v1/sim-cards-load-balancer/{uuid}/not-use-new-conversation  | success        |
	| sim-cards:detail                         | read SIM card details                                    | /api/v1/sim-cards/{uuid}                                         | success        |
	| sim-cards:list                           | list SIM cards                                           | /api/v1/sim-cards                                                | success        |
	| sim-cards:create                         | create a SIM card                                        | /api/v1/sim-cards                                                | success        |
	| sim-cards:delete                         | delete a SIM card                                        | /api/v1/sim-cards/{uuid}                                         | success        |
	| sim-cards:add-telegram-account           | attach a Telegram account to a SIM card                  | /api/v1/sim-cards/telegram-account                               | success        |
	| sim-cards:revoke-telegram-session        | revoke Telegram session for an account                   | /api/v1/sim-cards/telegram-account-revoke-session/{uuid}         | success        |
	| configurations:list                      | list configuration records                               | /api/v1/configurations                                           | success        |
	| configurations:detail                    | read a configuration value by key                        | /api/v1/configurations/{key}                                     | success        |
	| configurations:create                    | create a configuration value                             | /api/v1/configurations                                           | success        |
	| configurations:update                    | update a configuration value                             | /api/v1/configurations/{key}                                     | success        |
	| configurations:delete                    | delete a configuration value                             | /api/v1/configurations/{key}                                     | success        |
	| llm:create-conversation                  | create a MetaDialog conversation identifier              | /api/v1/llm/createConversationId                                 | success        |
	| llm:test-question                        | send a test question to the LLM and stream events        | /api/v1/llm/testQuestion                                         | success        |
	| conversation-statuses:detail             | read a conversation status                               | /api/v1/conversation-statuses/{uuid}                             | success        |
	| conversation-statuses:list               | list conversation statuses                               | /api/v1/conversation-statuses                                    | success        |
	| conversation-statuses:create             | create a conversation status                             | /api/v1/conversation-statuses                                    | success        |
	| conversation-statuses:update             | update a conversation status                             | /api/v1/conversation-statuses/{uuid}                             | success        |
	| conversation-statuses:delete             | delete a conversation status                             | /api/v1/conversation-statuses/{uuid}                             | success        |
	| collection-points:list                   | list collection points                                   | /api/v1/collection-point                                         | success        |
	| collection-points:detail                 | read a collection point                                  | /api/v1/collection-point/{uuid}                                  | success        |
	| collection-points:create                 | create a collection point                                | /api/v1/collection-point                                         | success        |
	| collection-points:update                 | update a collection point                                | /api/v1/collection-point/{uuid}                                  | success        |
	| collection-points:delete                 | delete a collection point                                | /api/v1/collection-point/{uuid}                                  | success        |
	| read-status-sync:start                   | start the read status sync flow                          | /api/v1/read-status-sync/start                                   | success        |
	| read-status-sync:stop                    | stop the read status sync flow                           | /api/v1/read-status-sync/stop                                    | success        |
	| read-status-sync:status                  | read the read status sync state                          | /api/v1/read-status-sync/status                                  | success        |
	| read-status-sync:flow-status             | inspect parent job status for read sync                  | /api/v1/read-status-sync/flow/{flowId}                           | success        |
	| read-status-sync:debug-jobs              | inspect active read sync jobs for debugging              | /api/v1/read-status-sync/debug/jobs                              | success        |

@roles @permissions @admin
Scenario Outline: Admin role access validation for <Permission> endpoint
	Given the user has "Admin" role
	When the Admin <Actions> to "<Endpoint>"
	Then the response should be <ExpectedResult>
    
Examples:
	| Permission                               | Actions                                                  | Endpoint                                                         | ExpectedResult           |
	| leads:list                               | get list CRM leads with filters                          | /api/v1/leads                                                    | Insufficient permissions |
	| leads:delete                             | delete an individual lead record                         | /api/v1/leads/{uuid}                                             | Insufficient permissions |
	| contact-conversations:get-messages       | read stored messages for a contact conversation          | /api/v1/conversation/{uuid}                                      | Insufficient permissions |
	| contact-conversations:start              | start a contact conversation session                     | /api/v1/conversation/start                                       | Insufficient permissions |
	| contact-conversations:stop               | stop an active contact conversation session              | /api/v1/conversation/stop                                        | Insufficient permissions |
	| regional-branches:create                 | create a single regional branch                          | /api/v1/regional-branches                                        | success                  |
	| regional-branches:create-many            | bulk insert regional branches                            | /api/v1/regional-branches/insert-many                            | success                  |
	| companies:list                           | list companies with pagination                           | /api/v1/companies                                                | success                  |
	| companies:detail                         | get company details with regional branches               | /api/v1/companies/{uuid}                                         | success                  |
	| companies:create                         | create a company record                                  | /api/v1/companies                                                | success                  |
	| contact-comments:create                  | add comments to a contact                                | /api/v1/comments-contact                                         | success                  |
	| contact-comments:delete-many             | delete multiple contact comments                         | /api/v1/comments-contact/comments-delete                         | Insufficient permissions |
	| contact-comments:update                  | update contact comments in bulk                          | /api/v1/comments-contact/{uuid}                                  | success                  |
	| contact-activity:sync-first-message      | sync read-first-message metrics from analytics           | /api/v1/contact-activity/sync-read-first-message                 | Insufficient permissions |
	| contact-activity:sync-analytics          | sync contact activity snapshots from analytics           | /api/v1/contact-activity/sync-from-analytics                     | Insufficient permissions |
	| contacts:list                            | list contacts with filtering                             | /api/v1/contacts                                                 | success                  |
	| contacts:create                          | create a contact                                         | /api/v1/contacts                                                 | success                  |
	| contacts:create-many                     | bulk-create contacts                                     | /api/v1/contacts/insert-many                                     | success                  |
	| contacts:delete-many                     | bulk delete contacts                                     | /api/v1/contacts/delete-many                                     | Insufficient permissions |
	| contacts:show-phone                      | reveal a contact phone number                            | /api/v1/contacts/show-phone                                      | success                  |
	| contacts:check-messengers                | check messenger availability for contacts                | /api/v1/contacts/check-messenger-many                            | success                  |
	| contacts:transferred-to-agent            | assign a contact to the operator                         | /api/v1/contacts/transferred-to-agent                            | success                  |
	| contacts:change-status                   | change contact status via webhook                        | /api/v1/contacts/change-status                                   | Insufficient permissions |
	| contacts:update                          | update contact data                                      | /api/v1/contacts/{uuid}                                          | success                  |
	| contacts:delete                          | delete a contact record                                  | /api/v1/contacts/{uuid}                                          | Insufficient permissions |
	| telegram:start-auth-code                 | start Telegram authentication using a code               | /api/v1/telegram/auth/code/start                                 | Insufficient permissions |
	| telegram:complete-auth-code              | complete Telegram code-based authentication              | /api/v1/telegram/auth/code/complete                              | Insufficient permissions |
	| telegram:complete-two-factor             | complete Telegram two-factor authentication              | /api/v1/telegram/auth/two-factor                                 | Insufficient permissions |
	| telegram:start-auth-qr                   | start the Telegram QR authentication flow                | /api/v1/telegram/auth/qr/start/{simCardUuid}                     | Insufficient permissions |
	| telegram:cancel-auth-qr                  | cancel the Telegram QR authentication flow               | /api/v1/telegram/auth/qr/cancel/{simCardUuid}                    | Insufficient permissions |
	| telegram:update-account-type             | update Telegram account type                             | /api/v1/telegram/account-type/{telegramAccountUuid}              | Insufficient permissions |
	| telegram:update-account-status           | update Telegram account status                           | /api/v1/telegram/account-status/{telegramAccountUuid}            | Insufficient permissions |
	| telegram:set-proxy                       | configure a proxy for a Telegram account                 | /api/v1/telegram/proxy/{telegramAccountUuid}                     | Insufficient permissions |
	| telegram:list-proxy-registry             | view proxy assignment registry                           | /api/v1/telegram/proxy/registry                                  | Insufficient permissions |
	| telegram:delete-proxy                    | delete a proxy assignment                                | /api/v1/telegram/proxy/{telegramAccountUuid}                     | Insufficient permissions |
	| telegram:toggle-proxy                    | toggle the active proxy flag                             | /api/v1/telegram/proxy/toggle-active-proxy/{telegramAccountUuid} | Insufficient permissions |
	| telegram:get-proxy-requirement           | read the proxy requirement setting                       | /api/v1/telegram/settings/proxy-requirement                      | Insufficient permissions |
	| telegram:update-proxy-requirement        | update the proxy requirement setting                     | /api/v1/telegram/settings/proxy-requirement                      | Insufficient permissions |
	| telegram:stream-qr-auth                  | stream Telegram QR authentication status updates         | /api/v1/telegram/auth/qr/status/{simCardUuid}                    | Insufficient permissions |
	| telegram:send-test-image                 | send the last group image to an operator for diagnostics | /api/v1/telegram/test-get-last-image-from-group-to-me/{uuid}     | Insufficient permissions |
	| analytics:list-events                    | list analytics events                                    | /api/v1/analytics/analytics-events                               | success                  |
	| analytics:list-campaign-targets          | list campaign targets                                    | /api/v1/analytics/campaign-targets                               | success                  |
	| analytics:query                          | retrieve a full analytics dataset                        | /api/v1/analytics/get-all-analytics                              | success                  |
	| analytics:hourly-timeline                | retrieve hourly analytics timeline data                  | /api/v1/analytics/hourly-timeline                                | success                  |
	| analytics:deactivate-orphaned-events     | deactivate analytics records for missing contacts        | /api/v1/analytics/deactivate-orphaned-events                     | Insufficient permissions |
	| analytics:list-orphaned-events           | list orphaned analytics entities                         | /api/v1/analytics/orphaned-contact-events                        | success                  |
	| messaging-sandbox:list                   | list messaging sandbox leads                             | /api/v1/messaging-sandbox                                        | Insufficient permissions |
	| messaging-sandbox:detail                 | get messaging sandbox lead details                       | /api/v1/messaging-sandbox/{uuid}                                 | Insufficient permissions |
	| messaging-sandbox:delete                 | delete a messaging sandbox lead                          | /api/v1/messaging-sandbox/{uuid}                                 | Insufficient permissions |
	| messaging-sandbox:start                  | start a sandbox conversation                             | /api/v1/messaging-sandbox/start                                  | Insufficient permissions |
	| messaging-sandbox:trigger                | trigger a sandbox conversation message                   | /api/v1/messaging-sandbox/trigger-message                        | Insufficient permissions |
	| messaging-sandbox:reset                  | reset a sandbox conversation                             | /api/v1/messaging-sandbox/reset                                  | Insufficient permissions |
	| prices:list                              | list price entries                                       | /api/v1/prices                                                   | Insufficient permissions |
	| prices:create                            | create a price entry                                     | /api/v1/prices                                                   | Insufficient permissions |
	| prices:update                            | update a price entry                                     | /api/v1/prices/{uuid}                                            | Insufficient permissions |
	| prices:delete                            | delete a price entry                                     | /api/v1/prices/{uuid}                                            | Insufficient permissions |
	| prices:delete-many                       | bulk delete price entries                                | /api/v1/prices/delete-many                                       | Insufficient permissions |
	| prices:find-public                       | look up public price quotes                              | /api/v1/prices/find-prices                                       | Insufficient permissions |
	| history:conversation-detail              | read history for a specific conversation                 | /api/v1/history/conversations/{conversationId}                   | success                  |
	| history:dialog-turns                     | list dialog turns for a conversation                     | /api/v1/history/conversations/{conversationId}/dialog-turns      | success                  |
	| history:dialog-messages                  | list messages for a dialog turn                          | /api/v1/history/dialog-turns/{id}/messages                       | success                  |
	| history:stream-conversation              | subscribe to conversation SSE events                     | /api/v1/history/events/conversation/{conversationId}             | success                  |
	| history:stream-event-type                | subscribe to SSE events by type                          | /api/v1/history/events/type/{eventType}                          | success                  |
	| history:list-conversations               | list history conversations                               | /api/v1/history/conversations                                    | success                  |
	| history:replay-events                    | replay stored history events                             | /api/v1/history/conversations/{conversationId}/events            | success                  |
	| history:restore-conversation             | restore a conversation from event store                  | /api/v1/history/conversations/{conversationId}/restore           | success                  |
	| history:analytics-stats                  | retrieve history event store analytics                   | /api/v1/history/analytics/statistics                             | success                  |
	| history:conversation-metrics             | read conversation metrics summary                        | /api/v1/history/conversations/{conversationId}/metrics           | success                  |
	| history:channel-analytics                | retrieve channel analytics over time                     | /api/v1/history/analytics/channel                                | success                  |
	| history:event-metrics                    | inspect history event stream metrics                     | /api/v1/history/events/metrics                                   | success                  |
	| history:queue-metrics                    | inspect history queue metrics                            | /api/v1/history/queue/metrics                                    | success                  |
	| users:list                               | list application users                                   | /api/v1/users                                                    | Insufficient permissions |
	| users:detail                             | read detailed information about a specific user          | /api/v1/users/{userUuid}                                         | Insufficient permissions |
	| users:create                             | create a new application user                            | /api/v1/users                                                    | Insufficient permissions |
	| users:update                             | update user metadata or access                           | /api/v1/users                                                    | Insufficient permissions |
	| users:delete                             | delete or deactivate a user                              | /api/v1/users                                                    | Insufficient permissions |
	| users:manage-roles                       | assign or revoke user roles within Logto                 | /api/v1/users/scopes/sync                                        | Insufficient permissions |
	| users:migrate                            | trigger Auth0-to-Logto user migration based on email     | /api/v1/users/migrations/auth0-to-logto                          | Insufficient permissions |
	| users:seed-scopes                        | synchronize API scopes with the Logto resource           | /api/v1/users/scopes/sync                                        | Insufficient permissions |
	| system-actions:list                      | list system actions for a user                           | /api/v1/system-action/{uuid}                                     | Insufficient permissions |
	| bulkgate:balance                         | read Bulkgate credit balance                             | /api/v1/bulkgate/balance                                         | Insufficient permissions |
	| bulkgate:send-message                    | send SMS via Bulkgate                                    | /api/v1/bulkgate/send                                            | Insufficient permissions |
	| bulkgate:send-ai-message                 | send AI-generated messages via Bulkgate                  | /api/v1/bulkgate/send-ai                                         | Insufficient permissions |
	| bulkgate:send-template-message           | send template-based messages via Bulkgate                | /api/v1/bulkgate/send-template                                   | Insufficient permissions |
	| bulkgate:price                           | calculate Bulkgate message price                         | /api/v1/bulkgate/price                                           | Insufficient permissions |
	| queue-jobs:list                          | list scheduler queue jobs                                | /api/v1/queue-job                                                | success                  |
	| activity-scheduler:list                  | list scheduled activities                                | /api/v1/activity-scheduler                                       | success                  |
	| activity-scheduler:list-with-campaigns   | list scheduled activities with campaigns                 | /api/v1/activity-scheduler/with-campaigns                        | success                  |
	| activity-scheduler:schedule              | trigger the activity scheduling workflow                 | /api/v1/activity-scheduler/schedule                              | success                  |
	| data-files:upload                        | upload files to managed storage                          | /api/v1/data-files                                               | success                  |
	| data-files:list                          | list stored files                                        | /api/v1/data-files                                               | Insufficient permissions |
	| data-files:delete                        | delete stored files                                      | /api/v1/data-files/{uuid}                                        | Insufficient permissions |
	| sim-card-balancer:telegram-limits        | read configured Telegram limits                          | /api/v1/sim-cards-load-balancer/telegram-limits                  | Insufficient permissions |
	| sim-card-balancer:best-messaging         | get the best SIM card for messaging                      | /api/v1/sim-cards-load-balancer/best-messaging                   | Insufficient permissions |
	| sim-card-balancer:best-checking          | get the best SIM card for checking workloads             | /api/v1/sim-cards-load-balancer/best-checking                    | Insufficient permissions |
	| sim-card-balancer:can-start-conversation | check if a SIM card can start a conversation             | /api/v1/sim-cards-load-balancer/{uuid}/can-start-conversation    | Insufficient permissions |
	| sim-card-balancer:load-stats             | inspect SIM card load statistics                         | /api/v1/sim-cards-load-balancer/load-statistics                  | Insufficient permissions |
	| sim-card-balancer:mark-flooded           | mark a SIM card as flooded                               | /api/v1/sim-cards-load-balancer/mark-as-flooded                  | Insufficient permissions |
	| sim-card-balancer:mark-recovered         | mark a SIM card as recovered                             | /api/v1/sim-cards-load-balancer/mark-as-recovered                | Insufficient permissions |
	| sim-card-balancer:flooded-accounts       | list flooded Telegram accounts                           | /api/v1/sim-cards-load-balancer/flooded-accounts                 | Insufficient permissions |
	| sim-card-balancer:toggle-not-use         | toggle the notUseNewConversation flag                    | /api/v1/sim-cards-load-balancer/{uuid}/not-use-new-conversation  | Insufficient permissions |
	| sim-cards:detail                         | read SIM card details                                    | /api/v1/sim-cards/{uuid}                                         | success                  |
	| sim-cards:list                           | list SIM cards                                           | /api/v1/sim-cards                                                | success                  |
	| sim-cards:create                         | create a SIM card                                        | /api/v1/sim-cards                                                | success                  |
	| sim-cards:delete                         | delete a SIM card                                        | /api/v1/sim-cards/{uuid}                                         | Insufficient permissions |
	| sim-cards:add-telegram-account           | attach a Telegram account to a SIM card                  | /api/v1/sim-cards/telegram-account                               | success                  |
	| sim-cards:revoke-telegram-session        | revoke Telegram session for an account                   | /api/v1/sim-cards/telegram-account-revoke-session/{uuid}         | success                  |
	| configurations:list                      | list configuration records                               | /api/v1/configurations                                           | success                  |
	| configurations:detail                    | read a configuration value by key                        | /api/v1/configurations/{key}                                     | success                  |
	| configurations:create                    | create a configuration value                             | /api/v1/configurations                                           | success                  |
	| configurations:update                    | update a configuration value                             | /api/v1/configurations/{key}                                     | success                  |
	| configurations:delete                    | delete a configuration value                             | /api/v1/configurations/{key}                                     | Insufficient permissions |
	| llm:create-conversation                  | create a MetaDialog conversation identifier              | /api/v1/llm/createConversationId                                 | success                  |
	| llm:test-question                        | send a test question to the LLM and stream events        | /api/v1/llm/testQuestion                                         | success                  |
	| conversation-statuses:detail             | read a conversation status                               | /api/v1/conversation-statuses/{uuid}                             | Insufficient permissions |
	| conversation-statuses:list               | list conversation statuses                               | /api/v1/conversation-statuses                                    | Insufficient permissions |
	| conversation-statuses:create             | create a conversation status                             | /api/v1/conversation-statuses                                    | Insufficient permissions |
	| conversation-statuses:update             | update a conversation status                             | /api/v1/conversation-statuses/{uuid}                             | Insufficient permissions |
	| conversation-statuses:delete             | delete a conversation status                             | /api/v1/conversation-statuses/{uuid}                             | Insufficient permissions |
	| collection-points:list                   | list collection points                                   | /api/v1/collection-point                                         | Insufficient permissions |
	| collection-points:detail                 | read a collection point                                  | /api/v1/collection-point/{uuid}                                  | Insufficient permissions |
	| collection-points:create                 | create a collection point                                | /api/v1/collection-point                                         | Insufficient permissions |
	| collection-points:update                 | update a collection point                                | /api/v1/collection-point/{uuid}                                  | Insufficient permissions |
	| collection-points:delete                 | delete a collection point                                | /api/v1/collection-point/{uuid}                                  | Insufficient permissions |
	| read-status-sync:start                   | start the read status sync flow                          | /api/v1/read-status-sync/start                                   | Insufficient permissions |
	| read-status-sync:stop                    | stop the read status sync flow                           | /api/v1/read-status-sync/stop                                    | Insufficient permissions |
	| read-status-sync:status                  | read the read status sync state                          | /api/v1/read-status-sync/status                                  | Insufficient permissions |
	| read-status-sync:flow-status             | inspect parent job status for read sync                  | /api/v1/read-status-sync/flow/{flowId}                           | Insufficient permissions |
	| read-status-sync:debug-jobs              | inspect active read sync jobs for debugging              | /api/v1/read-status-sync/debug/jobs                              | Insufficient permissions |

@roles @permissions @user
Scenario Outline: User role access validation for <Permission> endpoint
	Given the user has "User" role
	When the User <Actions> to "<Endpoint>"
	Then the response should be <ExpectedResult>
    
Examples:
	| Permission                               | Actions                                                  | Endpoint                                                         | ExpectedResult           |
	| leads:list                               | get list CRM leads with filters                          | /api/v1/leads                                                    | Insufficient permissions |
	| leads:delete                             | delete an individual lead record                         | /api/v1/leads/{uuid}                                             | Insufficient permissions |
	| contact-conversations:get-messages       | read stored messages for a contact conversation          | /api/v1/conversation/{uuid}                                      | Insufficient permissions |
	| contact-conversations:start              | start a contact conversation session                     | /api/v1/conversation/start                                       | Insufficient permissions |
	| contact-conversations:stop               | stop an active contact conversation session              | /api/v1/conversation/stop                                        | Insufficient permissions |
	| regional-branches:create                 | create a single regional branch                          | /api/v1/regional-branches                                        | Insufficient permissions |
	| regional-branches:create-many            | bulk insert regional branches                            | /api/v1/regional-branches/insert-many                            | Insufficient permissions |
	| companies:list                           | list companies with pagination                           | /api/v1/companies                                                | Insufficient permissions |
	| companies:detail                         | get company details with regional branches               | /api/v1/companies/{uuid}                                         | Insufficient permissions |
	| companies:create                         | create a company record                                  | /api/v1/companies                                                | Insufficient permissions |
	| contact-comments:create                  | add comments to a contact                                | /api/v1/comments-contact                                         | Insufficient permissions |
	| contact-comments:delete-many             | delete multiple contact comments                         | /api/v1/comments-contact/comments-delete                         | Insufficient permissions |
	| contact-comments:update                  | update contact comments in bulk                          | /api/v1/comments-contact/{uuid}                                  | Insufficient permissions |
	| contact-activity:sync-first-message      | sync read-first-message metrics from analytics           | /api/v1/contact-activity/sync-read-first-message                 | Insufficient permissions |
	| contact-activity:sync-analytics          | sync contact activity snapshots from analytics           | /api/v1/contact-activity/sync-from-analytics                     | Insufficient permissions |
	| contacts:list                            | list contacts with filtering                             | /api/v1/contacts                                                 | success                  |
	| contacts:create                          | create a contact                                         | /api/v1/contacts                                                 | Insufficient permissions |
	| contacts:create-many                     | bulk-create contacts                                     | /api/v1/contacts/insert-many                                     | Insufficient permissions |
	| contacts:delete-many                     | bulk delete contacts                                     | /api/v1/contacts/delete-many                                     | Insufficient permissions |
	| contacts:show-phone                      | reveal a contact phone number                            | /api/v1/contacts/show-phone                                      | Insufficient permissions |
	| contacts:check-messengers                | check messenger availability for contacts                | /api/v1/contacts/check-messenger-many                            | Insufficient permissions |
	| contacts:transferred-to-agent            | assign a contact to the operator                         | /api/v1/contacts/transferred-to-agent                            | Insufficient permissions |
	| contacts:change-status                   | change contact status via webhook                        | /api/v1/contacts/change-status                                   | Insufficient permissions |
	| contacts:update                          | update contact data                                      | /api/v1/contacts/{uuid}                                          | Insufficient permissions |
	| contacts:delete                          | delete a contact record                                  | /api/v1/contacts/{uuid}                                          | Insufficient permissions |
	| telegram:start-auth-code                 | start Telegram authentication using a code               | /api/v1/telegram/auth/code/start                                 | Insufficient permissions |
	| telegram:complete-auth-code              | complete Telegram code-based authentication              | /api/v1/telegram/auth/code/complete                              | Insufficient permissions |
	| telegram:complete-two-factor             | complete Telegram two-factor authentication              | /api/v1/telegram/auth/two-factor                                 | Insufficient permissions |
	| telegram:start-auth-qr                   | start the Telegram QR authentication flow                | /api/v1/telegram/auth/qr/start/{simCardUuid}                     | Insufficient permissions |
	| telegram:cancel-auth-qr                  | cancel the Telegram QR authentication flow               | /api/v1/telegram/auth/qr/cancel/{simCardUuid}                    | Insufficient permissions |
	| telegram:update-account-type             | update Telegram account type                             | /api/v1/telegram/account-type/{telegramAccountUuid}              | Insufficient permissions |
	| telegram:update-account-status           | update Telegram account status                           | /api/v1/telegram/account-status/{telegramAccountUuid}            | Insufficient permissions |
	| telegram:set-proxy                       | configure a proxy for a Telegram account                 | /api/v1/telegram/proxy/{telegramAccountUuid}                     | Insufficient permissions |
	| telegram:list-proxy-registry             | view proxy assignment registry                           | /api/v1/telegram/proxy/registry                                  | Insufficient permissions |
	| telegram:delete-proxy                    | delete a proxy assignment                                | /api/v1/telegram/proxy/{telegramAccountUuid}                     | Insufficient permissions |
	| telegram:toggle-proxy                    | toggle the active proxy flag                             | /api/v1/telegram/proxy/toggle-active-proxy/{telegramAccountUuid} | Insufficient permissions |
	| telegram:get-proxy-requirement           | read the proxy requirement setting                       | /api/v1/telegram/settings/proxy-requirement                      | Insufficient permissions |
	| telegram:update-proxy-requirement        | update the proxy requirement setting                     | /api/v1/telegram/settings/proxy-requirement                      | Insufficient permissions |
	| telegram:stream-qr-auth                  | stream Telegram QR authentication status updates         | /api/v1/telegram/auth/qr/status/{simCardUuid}                    | Insufficient permissions |
	| telegram:send-test-image                 | send the last group image to an operator for diagnostics | /api/v1/telegram/test-get-last-image-from-group-to-me/{uuid}     | Insufficient permissions |
	| analytics:list-events                    | list analytics events                                    | /api/v1/analytics/analytics-events                               | Insufficient permissions |
	| analytics:list-campaign-targets          | list campaign targets                                    | /api/v1/analytics/campaign-targets                               | Insufficient permissions |
	| analytics:query                          | retrieve a full analytics dataset                        | /api/v1/analytics/get-all-analytics                              | Insufficient permissions |
	| analytics:hourly-timeline                | retrieve hourly analytics timeline data                  | /api/v1/analytics/hourly-timeline                                | Insufficient permissions |
	| analytics:deactivate-orphaned-events     | deactivate analytics records for missing contacts        | /api/v1/analytics/deactivate-orphaned-events                     | Insufficient permissions |
	| analytics:list-orphaned-events           | list orphaned analytics entities                         | /api/v1/analytics/orphaned-contact-events                        | Insufficient permissions |
	| messaging-sandbox:list                   | list messaging sandbox leads                             | /api/v1/messaging-sandbox                                        | Insufficient permissions |
	| messaging-sandbox:detail                 | get messaging sandbox lead details                       | /api/v1/messaging-sandbox/{uuid}                                 | Insufficient permissions |
	| messaging-sandbox:delete                 | delete a messaging sandbox lead                          | /api/v1/messaging-sandbox/{uuid}                                 | Insufficient permissions |
	| messaging-sandbox:start                  | start a sandbox conversation                             | /api/v1/messaging-sandbox/start                                  | Insufficient permissions |
	| messaging-sandbox:trigger                | trigger a sandbox conversation message                   | /api/v1/messaging-sandbox/trigger-message                        | Insufficient permissions |
	| messaging-sandbox:reset                  | reset a sandbox conversation                             | /api/v1/messaging-sandbox/reset                                  | Insufficient permissions |
	| prices:list                              | list price entries                                       | /api/v1/prices                                                   | Insufficient permissions |
	| prices:create                            | create a price entry                                     | /api/v1/prices                                                   | Insufficient permissions |
	| prices:update                            | update a price entry                                     | /api/v1/prices/{uuid}                                            | Insufficient permissions |
	| prices:delete                            | delete a price entry                                     | /api/v1/prices/{uuid}                                            | Insufficient permissions |
	| prices:delete-many                       | bulk delete price entries                                | /api/v1/prices/delete-many                                       | Insufficient permissions |
	| prices:find-public                       | look up public price quotes                              | /api/v1/prices/find-prices                                       | Insufficient permissions |
	| history:conversation-detail              | read history for a specific conversation                 | /api/v1/history/conversations/{conversationId}                   | success                  |
	| history:dialog-turns                     | list dialog turns for a conversation                     | /api/v1/history/conversations/{conversationId}/dialog-turns      | success                  |
	| history:dialog-messages                  | list messages for a dialog turn                          | /api/v1/history/dialog-turns/{id}/messages                       | success                  |
	| history:stream-conversation              | subscribe to conversation SSE events                     | /api/v1/history/events/conversation/{conversationId}             | success                  |
	| history:stream-event-type                | subscribe to SSE events by type                          | /api/v1/history/events/type/{eventType}                          | success                  |
	| history:list-conversations               | list history conversations                               | /api/v1/history/conversations                                    | success                  |
	| history:replay-events                    | replay stored history events                             | /api/v1/history/conversations/{conversationId}/events            | Insufficient permissions |
	| history:restore-conversation             | restore a conversation from event store                  | /api/v1/history/conversations/{conversationId}/restore           | Insufficient permissions |
	| history:analytics-stats                  | retrieve history event store analytics                   | /api/v1/history/analytics/statistics                             | Insufficient permissions |
	| history:conversation-metrics             | read conversation metrics summary                        | /api/v1/history/conversations/{conversationId}/metrics           | Insufficient permissions |
	| history:channel-analytics                | retrieve channel analytics over time                     | /api/v1/history/analytics/channel                                | Insufficient permissions |
	| history:event-metrics                    | inspect history event stream metrics                     | /api/v1/history/events/metrics                                   | Insufficient permissions |
	| history:queue-metrics                    | inspect history queue metrics                            | /api/v1/history/queue/metrics                                    | Insufficient permissions |
	| users:list                               | list application users                                   | /api/v1/users                                                    | Insufficient permissions |
	| users:detail                             | read detailed information about a specific user          | /api/v1/users/{userUuid}                                         | Insufficient permissions |
	| users:create                             | create a new application user                            | /api/v1/users                                                    | Insufficient permissions |
	| users:update                             | update user metadata or access                           | /api/v1/users                                                    | Insufficient permissions |
	| users:delete                             | delete or deactivate a user                              | /api/v1/users                                                    | Insufficient permissions |
	| users:manage-roles                       | assign or revoke user roles within Logto                 | /api/v1/users/scopes/sync                                        | Insufficient permissions |
	| users:migrate                            | trigger Auth0-to-Logto user migration based on email     | /api/v1/users/migrations/auth0-to-logto                          | Insufficient permissions |
	| users:seed-scopes                        | synchronize API scopes with the Logto resource           | /api/v1/users/scopes/sync                                        | Insufficient permissions |
	| system-actions:list                      | list system actions for a user                           | /api/v1/system-action/{uuid}                                     | Insufficient permissions |
	| bulkgate:balance                         | read Bulkgate credit balance                             | /api/v1/bulkgate/balance                                         | Insufficient permissions |
	| bulkgate:send-message                    | send SMS via Bulkgate                                    | /api/v1/bulkgate/send                                            | Insufficient permissions |
	| bulkgate:send-ai-message                 | send AI-generated messages via Bulkgate                  | /api/v1/bulkgate/send-ai                                         | Insufficient permissions |
	| bulkgate:send-template-message           | send template-based messages via Bulkgate                | /api/v1/bulkgate/send-template                                   | Insufficient permissions |
	| bulkgate:price                           | calculate Bulkgate message price                         | /api/v1/bulkgate/price                                           | Insufficient permissions |
	| queue-jobs:list                          | list scheduler queue jobs                                | /api/v1/queue-job                                                | Insufficient permissions |
	| activity-scheduler:list                  | list scheduled activities                                | /api/v1/activity-scheduler                                       | Insufficient permissions |
	| activity-scheduler:list-with-campaigns   | list scheduled activities with campaigns                 | /api/v1/activity-scheduler/with-campaigns                        | Insufficient permissions |
	| activity-scheduler:schedule              | trigger the activity scheduling workflow                 | /api/v1/activity-scheduler/schedule                              | Insufficient permissions |
	| data-files:upload                        | upload files to managed storage                          | /api/v1/data-files                                               | Insufficient permissions |
	| data-files:list                          | list stored files                                        | /api/v1/data-files                                               | Insufficient permissions |
	| data-files:delete                        | delete stored files                                      | /api/v1/data-files/{uuid}                                        | Insufficient permissions |
	| sim-card-balancer:telegram-limits        | read configured Telegram limits                          | /api/v1/sim-cards-load-balancer/telegram-limits                  | Insufficient permissions |
	| sim-card-balancer:best-messaging         | get the best SIM card for messaging                      | /api/v1/sim-cards-load-balancer/best-messaging                   | Insufficient permissions |
	| sim-card-balancer:best-checking          | get the best SIM card for checking workloads             | /api/v1/sim-cards-load-balancer/best-checking                    | Insufficient permissions |
	| sim-card-balancer:can-start-conversation | check if a SIM card can start a conversation             | /api/v1/sim-cards-load-balancer/{uuid}/can-start-conversation    | Insufficient permissions |
	| sim-card-balancer:load-stats             | inspect SIM card load statistics                         | /api/v1/sim-cards-load-balancer/load-statistics                  | Insufficient permissions |
	| sim-card-balancer:mark-flooded           | mark a SIM card as flooded                               | /api/v1/sim-cards-load-balancer/mark-as-flooded                  | Insufficient permissions |
	| sim-card-balancer:mark-recovered         | mark a SIM card as recovered                             | /api/v1/sim-cards-load-balancer/mark-as-recovered                | Insufficient permissions |
	| sim-card-balancer:flooded-accounts       | list flooded Telegram accounts                           | /api/v1/sim-cards-load-balancer/flooded-accounts                 | Insufficient permissions |
	| sim-card-balancer:toggle-not-use         | toggle the notUseNewConversation flag                    | /api/v1/sim-cards-load-balancer/{uuid}/not-use-new-conversation  | Insufficient permissions |
	| sim-cards:detail                         | read SIM card details                                    | /api/v1/sim-cards/{uuid}                                         | Insufficient permissions |
	| sim-cards:list                           | list SIM cards                                           | /api/v1/sim-cards                                                | Insufficient permissions |
	| sim-cards:create                         | create a SIM card                                        | /api/v1/sim-cards                                                | Insufficient permissions |
	| sim-cards:delete                         | delete a SIM card                                        | /api/v1/sim-cards/{uuid}                                         | Insufficient permissions |
	| sim-cards:add-telegram-account           | attach a Telegram account to a SIM card                  | /api/v1/sim-cards/telegram-account                               | Insufficient permissions |
	| sim-cards:revoke-telegram-session        | revoke Telegram session for an account                   | /api/v1/sim-cards/telegram-account-revoke-session/{uuid}         | Insufficient permissions |
	| configurations:list                      | list configuration records                               | /api/v1/configurations                                           | Insufficient permissions |
	| configurations:detail                    | read a configuration value by key                        | /api/v1/configurations/{key}                                     | Insufficient permissions |
	| configurations:create                    | create a configuration value                             | /api/v1/configurations                                           | Insufficient permissions |
	| configurations:update                    | update a configuration value                             | /api/v1/configurations/{key}                                     | Insufficient permissions |
	| configurations:delete                    | delete a configuration value                             | /api/v1/configurations/{key}                                     | Insufficient permissions |
	| llm:create-conversation                  | create a MetaDialog conversation identifier              | /api/v1/llm/createConversationId                                 | Insufficient permissions |
	| llm:test-question                        | send a test question to the LLM and stream events        | /api/v1/llm/testQuestion                                         | Insufficient permissions |
	| conversation-statuses:detail             | read a conversation status                               | /api/v1/conversation-statuses/{uuid}                             | Insufficient permissions |
	| conversation-statuses:list               | list conversation statuses                               | /api/v1/conversation-statuses                                    | Insufficient permissions |
	| conversation-statuses:create             | create a conversation status                             | /api/v1/conversation-statuses                                    | Insufficient permissions |
	| conversation-statuses:update             | update a conversation status                             | /api/v1/conversation-statuses/{uuid}                             | Insufficient permissions |
	| conversation-statuses:delete             | delete a conversation status                             | /api/v1/conversation-statuses/{uuid}                             | Insufficient permissions |
	| collection-points:list                   | list collection points                                   | /api/v1/collection-point                                         | Insufficient permissions |
	| collection-points:detail                 | read a collection point                                  | /api/v1/collection-point/{uuid}                                  | Insufficient permissions |
	| collection-points:create                 | create a collection point                                | /api/v1/collection-point                                         | Insufficient permissions |
	| collection-points:update                 | update a collection point                                | /api/v1/collection-point/{uuid}                                  | Insufficient permissions |
	| collection-points:delete                 | delete a collection point                                | /api/v1/collection-point/{uuid}                                  | Insufficient permissions |
	| read-status-sync:start                   | start the read status sync flow                          | /api/v1/read-status-sync/start                                   | Insufficient permissions |
	| read-status-sync:stop                    | stop the read status sync flow                           | /api/v1/read-status-sync/stop                                    | Insufficient permissions |
	| read-status-sync:status                  | read the read status sync state                          | /api/v1/read-status-sync/status                                  | Insufficient permissions |
	| read-status-sync:flow-status             | inspect parent job status for read sync                  | /api/v1/read-status-sync/flow/{flowId}                           | Insufficient permissions |
	| read-status-sync:debug-jobs              | inspect active read sync jobs for debugging              | /api/v1/read-status-sync/debug/jobs                              | Insufficient permissions |