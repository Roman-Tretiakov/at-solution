@JN @SalesOutreach @CampaignOrchestratorV2 @GUI @SO-11
Feature: Campaign Creation and Configuration
    As an authorized user of Menora-Trading system
    I want to create and configure messaging campaigns
    So that I can send targeted messages to contacts via multiple channels

#Block 1: Campaign Creation & Configuration
@p1 @positive @smoke
Scenario: Create a new Telegram campaign with minimum required fields
	Given user is authorized in the system
	And user is on the Campaigns page
	When user clicks "Create Campaign" button
	Then campaign creation wizard opens
	When user fills in required fields
	| field           | value                  |
	| name            | Test Telegram Campaign |
	| channel         | TELEGRAM               |
	| messageTemplate | Hello {{firstName}}!   |
	And user clicks "Save as Draft" button
	Then campaign is created with status "DRAFT"
	And campaign appears in campaigns list
	And success message is displayed

@p1 @positive @smoke
Scenario: Create campaign with full configuration including scheduling
	Given user is authorized in the system
	And user is on campaign creation wizard
	When user fills in campaign details
	| field                   | value                                         |
	| name                    | Full Config Campaign                          |
	| description             | Test campaign with all options                |
	| channel                 | TELEGRAM                                      |
	| campaignType            | ONE_TIME                                      |
	| campaignPriority        | HIGH                                          |
	| messageTemplate.type    | TEXT                                          |
	| messageTemplate.content | Hello {{firstName}}, we have a special offer! |
	| timezone                | Europe/Kiev                                   |
	And user configures sending windows
	| start | end   | days      |
	| 09:00 | 12:00 | 1,2,3,4,5 |
	| 14:00 | 18:00 | 1,2,3,4,5 |
	And user sets frequency caps
	| capType | limit |
	| hourly  |     2 |
	| daily   |    10 |
	And user excludes weekends
	And user sets quiet hours from "22:00" to "08:00"
	And user clicks "Save as Draft"
	Then campaign is created successfully
	And all configurations are saved
	And campaign status is "DRAFT"

@p1 @negative
Scenario: Attempt to create campaign without required fields
	Given user is on campaign creation wizard
	When user tries to save campaign without filling required fields
	Then validation error is displayed
	And error message indicates missing fields: "name, channel, messageTemplate"
	And campaign is not created

@p2 @negative
Scenario: Attempt to create campaign with invalid name length
	Given user is on campaign creation wizard
	When user enters campaign name with 256 characters
	And user fills other required fields correctly
	And user clicks "Save as Draft"
	Then validation error is displayed
	And error message is "Campaign name must not exceed 255 characters"
	And campaign is not created

@p1 @positive
Scenario: Validate campaign configuration before scheduling
	Given campaign "Test Campaign" exists with status "DRAFT"
	And campaign has 100 phone number targets
	And user is viewing campaign details
	When user clicks "Validate" button
	Then validation process starts
	And validation result shows
	| field                     | value |
	| valid                     | true  |
	| totalPhoneNumbers         |   100 |
	| withMessengerAvailable    |    95 |
	| withoutMessengerAvailable |     5 |
	| conflictCount             |     0 |
	And success message "Campaign is ready to schedule" is displayed

@p2 @negative
Scenario: Validation fails when no phone numbers available for channel
	Given campaign "Invalid Campaign" exists with status "DRAFT"
	And campaign targets 50 contacts
	And none of the contacts have Telegram messenger available
	When user validates the campaign
	Then validation fails
	And error message is "No phone numbers available for selected channel"
	And user cannot schedule the campaign

@p1 @positive
Scenario: Edit draft campaign configuration
	Given campaign "Draft Campaign" exists with status "DRAFT"
	And user is viewing campaign details
	When user clicks "Edit" button
	And user changes campaign name to "Updated Campaign Name"
	And user changes message template to "New message content"
	And user clicks "Save Changes"
	Then campaign is updated successfully
	And changes are persisted
	And success message is displayed

@p2 @negative
Scenario: Attempt to edit campaign in non-draft status
	Given campaign "Running Campaign" exists with status "RUNNING"
	When user tries to edit campaign configuration
	Then edit action is disabled
	And information message is displayed: "Only DRAFT campaigns can be edited"

@p1 @positive
Scenario: Delete draft campaign
	Given campaign "To Delete" exists with status "DRAFT"
	And user is viewing campaigns list
	When user selects campaign "To Delete"
	And user clicks "Delete" button
	And user confirms deletion
	Then campaign is deleted from database
	And campaign disappears from campaigns list
	And success message is displayed

# Block 2: Campaign Lifecycle Management
@p1 @positive @smoke
Scenario: Schedule a draft campaign for future execution
	Given campaign "Future Campaign" exists with status "DRAFT"
	And campaign has 50 valid phone number targets
	And user is viewing campaign details
	When user clicks "Schedule" button
	And user selects scheduled start time "2026-01-30T10:00:00+02:00"
	And user confirms scheduling
	Then campaign status changes to "SCHEDULED"
	And scheduledStartAt field is set to selected time
	And message sends are created in "PENDING" status
	And success message "Campaign scheduled successfully" is displayed

@p1 @positive @smoke
Scenario: Start campaign immediately
	Given campaign "Immediate Campaign" exists with status "DRAFT"
	And campaign has valid configuration and targets
	When user clicks "Start Now" button
	And user confirms immediate start
	Then campaign status changes to "RUNNING"
	And startedAt timestamp is recorded
	And message sends transition to "SCHEDULED" status
	And campaign execution begins
	And WebSocket updates show real-time progress

@p1 @positive
Scenario: Auto-start scheduled campaign at scheduled time
	Given campaign "Scheduled Campaign" exists with status "SCHEDULED"
	And scheduledStartAt is "2026-01-27T14:00:00+02:00"
	When system time reaches "2026-01-27T14:00:00+02:00"
	Then scheduler service triggers campaign start
	And campaign status changes to "RUNNING"
	And message sends begin processing
	And audit log records "CAMPAIGN_STARTED" event

@p1 @positive
Scenario: Pause running campaign
	Given campaign "Running Campaign" exists with status "RUNNING"
	And some messages are being sent
	When user clicks "Pause" button
	And user confirms pause action
	Then campaign status changes to "PAUSED"
	And all queued jobs are paused
	And no new messages are sent
	And audit log records "CAMPAIGN_PAUSED" event

@p1 @positive
Scenario: Resume paused campaign
	Given campaign "Paused Campaign" exists with status "PAUSED"
	And user is viewing campaign details
	When user clicks "Resume" button
	Then campaign status changes to "RUNNING"
	And queued jobs resume processing
	And messages continue being sent
	And audit log records "CAMPAIGN_RESUMED" event

@p1 @positive
Scenario: Campaign auto-completes when all sends reach terminal states
	Given campaign "Almost Done" exists with status "RUNNING"
	And campaign has 100 total sends
	And 98 sends are in "READ" status
	And 1 send is in "FAILED" status
	And 1 send is in "DELIVERED" status
	When last send transitions to "READ" status
	Then system checks all sends are terminal (READ, FAILED, CANCELLED)
	And campaign status automatically changes to "COMPLETED"
	And completedAt timestamp is recorded
	And audit log records "CAMPAIGN_COMPLETED" event
	And final statistics are calculated

@p1 @positive
Scenario: Manually cancel campaign
	Given campaign "To Cancel" exists with status "RUNNING"
	And user is viewing campaign details
	When user clicks "Cancel" button
	And user enters cancellation reason "Business decision"
	And user confirms cancellation
	Then campaign status changes to "CANCELLED"
	And all pending sends are marked as "CANCELLED"
	And all queued jobs are removed
	And audit log records "CAMPAIGN_CANCELLED" with reason

@p2 @negative
Scenario: Attempt invalid state transition DRAFT to COMPLETED
	Given campaign exists with status "DRAFT"
	When system attempts to transition campaign to "COMPLETED" status
	Then transition is rejected
	And error message is "Invalid transition: COMPLETE not allowed from DRAFT"
	And campaign remains in "DRAFT" status

@p2 @negative
Scenario: Attempt to pause campaign that is not running
	Given campaign exists with status "SCHEDULED"
	When user tries to pause the campaign
	Then pause action is disabled in UI
	And campaign status remains "SCHEDULED"

@p1 @positive
Scenario: Campaign state is persisted and restored after system restart
	Given campaign "State Test" exists with status "RUNNING"
	And campaign has processed 50 of 100 sends
	And campaign state machine snapshot is persisted to database
	When system restarts
	And campaign data is reloaded
	Then campaign status is restored as "RUNNING"
	And sent count is restored as 50
	And campaign execution continues from current state
	And no duplicate sends occur

# Block 3: Multi-Channel Support
@p1 @positive @smoke
Scenario: Create Telegram campaign with channel-specific configuration
	Given user is creating a new campaign
	When user selects channel "TELEGRAM"
	And user configures Telegram-specific settings
	| setting                  | value |
	| maxSendsPerDayPerAccount |    20 |
	| intervalBetweenSendsMs   | 30000 |
	And user saves campaign
	Then campaign is created with channel "TELEGRAM"
	And per-account queues are configured for Telegram
	And rate limit of 30 seconds is applied

@p1 @positive
Scenario: Create Viber campaign with API rate limiting
	Given user is creating a new campaign
	When user selects channel "VIBER"
	And user provides message template
	And user saves campaign
	Then campaign is created with channel "VIBER"
	And single channel queue is configured
	And Viber API rate limits are configured

@p1 @positive
Scenario: Create Email campaign with SMTP configuration
	Given user is creating a new campaign
	When user selects channel "EMAIL"
	And user provides email template with subject and body
	And user saves campaign
	Then campaign is created with channel "EMAIL"
	And SMTP provider settings are validated
	And email queue is configured

@p1 @positive
Scenario: View channel health status for all accounts
	Given user is on Health Dashboard
	When page loads
	Then health status is displayed for all channels
	| channel  | status   | healthyAccounts | degradedAccounts |
	| TELEGRAM | HEALTHY  |              10 |                1 |
	| VIBER    | HEALTHY  |               5 |                0 |
	| EMAIL    | DEGRADED |               3 |                2 |

@p2 @positive
Scenario: Telegram rate limit enforcement per account
	Given Telegram campaign is running
	And account "Account-1" has sent a message
	When system attempts to send next message via "Account-1"
	Then system waits 30 seconds before sending
	And no rate limit violations occur

@p1 @positive
Scenario: Failover to alternative channel when configured
	Given campaign "Failover Test" has failover enabled
	And primary channel is "TELEGRAM"
	And failover channel is "VIBER"
	And failover delay is 60 minutes
	When message fails to send via Telegram after 3 retries
	And 60 minutes have passed
	Then system creates new send via Viber channel
	And audit log records failover decision

# Block 4: Phone Number Targeting & Conflict Detection
@p1 @positive @smoke
Scenario: Target phone numbers directly via UUIDs
	Given user is configuring campaign targeting
	When user selects targeting mode "Phone Numbers"
	And user provides phone number UUIDs list
	| phoneNumberUuid             |
	| 550e8400-e29b-41d4-a716-001 |
	| 550e8400-e29b-41d4-a716-002 |
	| 550e8400-e29b-41d4-a716-003 |
	Then campaign targets 3 phone numbers directly
	And targeting summary shows totalPhoneNumbers = 3

@p1 @positive
Scenario: Target contacts with FIRST_AVAILABLE phone selection mode
	Given user is configuring campaign targeting
	When user selects targeting mode "Contacts"
	And user provides contact UUIDs
	And user sets phoneNumberSelectionMode to "FIRST_AVAILABLE"
	Then system expands to phone numbers
	And only first available phone number per contact is selected
	And targeting summary shows expansion results

@p1 @positive
Scenario: Target contacts with PREFER_VERIFIED phone selection mode
	Given contact "John Doe" has 3 phone numbers
	| phoneNumber   | valid | telegramDefined |
	| +380991111111 | false | true            |
	| +380992222222 | true  | true            |
	| +380993333333 | false | true            |
	When user targets contact "John Doe" with mode "PREFER_VERIFIED"
	Then system selects phone number "+380992222222"

@p1 @positive @smoke
Scenario: Detect conflict - same phone same channel active campaign
	Given campaign "Campaign A" exists with status "RUNNING"
	And "Campaign A" targets phone "+380991111111" via "TELEGRAM"
	When user creates campaign "Campaign B" targeting same phone via "TELEGRAM"
	And user validates "Campaign B"
	Then conflict is detected
	And conflict details show
	| phoneNumber   | conflictingCampaign | status  | channel  |
	| +380991111111 | Campaign A          | RUNNING | TELEGRAM |
	And warning message is displayed

@p1 @negative
Scenario: No conflict detected - same phone different channel
	Given campaign "Campaign A" targets phone "+380991111111" via "TELEGRAM"
	And "Campaign A" has status "RUNNING"
	When user creates campaign "Campaign B" targeting same phone via "VIBER"
	And user validates "Campaign B"
	Then no conflict is detected
	And validation passes

@p2 @positive
Scenario: Exclude specific phone numbers from targeting
	Given user is configuring campaign targeting
	And user targets 100 phone numbers
	When user adds exclusion list
	| phoneNumberUuid             |
	| 550e8400-e29b-41d4-a716-005 |
	| 550e8400-e29b-41d4-a716-010 |
	Then targeting summary shows totalPhoneNumbers = 98
	And excludedCount = 2

@p2 @positive
Scenario: Filter contacts with messenger availability for channel
	Given 50 contacts exist in system
	And 40 contacts have Telegram messenger defined
	And 10 contacts don't have Telegram messenger
	When user creates Telegram campaign targeting all 50 contacts
	Then system filters to 40 contacts with Telegram available
	And targeting summary shows withMessengerAvailable = 40
	And withoutMessengerAvailable = 10

# Block 5: Scheduling & Capacity Management
@p1 @positive @smoke
Scenario: Schedule campaign with sending windows
	Given user is configuring campaign schedule
	When user sets sending windows
	| start | end   | timezone    | days      |
	| 09:00 | 12:00 | Europe/Kiev | 1,2,3,4,5 |
	| 14:00 | 17:00 | Europe/Kiev | 1,2,3,4,5 |
	And user schedules campaign start for "2026-02-01T09:00:00"
	Then campaign respects sending windows
	And messages are only sent during configured time ranges
	And no messages sent outside windows

@p1 @positive
Scenario: Configure quiet hours to prevent night messaging
	Given user is configuring campaign
	When user sets quiet hours from "22:00" to "08:00"
	And user excludes weekends
	Then no messages are sent between 22:00 and 08:00
	And no messages are sent on Saturday and Sunday
	And audit log records quiet hours configuration

@p1 @positive @smoke
Scenario: View capacity forecast before scheduling
	Given user has created campaign targeting 500 phone numbers
	And campaign channel is Telegram
	And user is on campaign preview page
	When user clicks "Preview Schedule" button
	Then capacity forecast is calculated and displayed
	| metric              | value             |
	| totalRecipients     |               500 |
	| estimatedDurationMs | 7200000 (2 hours) |
	| healthyAccounts     |                10 |
	| totalDailyCapacity  |               200 |
	And estimatedCompletionAt is calculated

@p1 @positive
Scenario: Receive resource recommendations when capacity is insufficient
	Given campaign targets 1000 phone numbers
	And only 2 Telegram accounts are healthy
	And total daily capacity is 40
	When user previews schedule
	Then system calculates 1000/40 = 25 days needed
	And recommendation is provided
	| resourceType     | currentCount | recommendedCount | reason                         |
	| TELEGRAM_ACCOUNT |            2 |               50 | To complete in reasonable time |
	And bottleneck "ACCOUNT_COUNT" with severity "HIGH" is identified

@p2 @positive
Scenario: Schedule campaign respecting frequency caps
	Given contact "John Doe" was sent message 2 hours ago
	And campaign has frequency cap: hourly=1
	When system tries to schedule message to "John Doe"
	Then message is deferred until hourly cap window expires
	And send status is "CAPPED"
	And deferredUntil is set to appropriate time

@p1 @positive
Scenario: Calculate precise duration with sending windows
	Given campaign targets 100 recipients
	And sending windows are Monday-Friday 9:00-18:00
	And 5 healthy accounts available
	When capacity is calculated
	Then system accounts for window restrictions
	And duration is longer than continuous sending
	And weekend days are excluded from calculation

# Block 6: Real-Time Monitoring & Analytics
@p1 @positive @smoke
Scenario: View real-time campaign progress via WebSocket
	Given campaign "Live Campaign" is running
	And user is viewing campaign dashboard
	When messages are being sent
	Then WebSocket connection is established
	And progress updates arrive in real-time
	And dashboard displays current stats
	| metric          | value |
	| totalRecipients |   100 |
	| sentCount       |    45 |
	| deliveredCount  |    40 |
	| failedCount     |     2 |
	And progress bar updates automatically

@p1 @positive
Scenario: Track message send status transitions
	Given message send exists for phone "+380991111111"
	And user is viewing send details
	When send transitions through states
	| fromStatus | toStatus  | timestamp           |
	| PENDING    | SCHEDULED | 2026-01-27T10:00:00 |
	| SCHEDULED  | SENDING   | 2026-01-27T10:05:00 |
	| SENDING    | SENT      | 2026-01-27T10:05:10 |
	| SENT       | DELIVERED | 2026-01-27T10:05:15 |
	| DELIVERED  | READ      | 2026-01-27T10:10:00 |
	Then each transition is recorded in database
	And UI shows current status "READ"
	And status history is available

@p1 @positive @smoke
Scenario: View campaign funnel metrics
	Given campaign "Metrics Test" is completed
	And campaign had 1000 sends
	When user views analytics dashboard
	Then funnel metrics are displayed
	| stage     | count | rate  |
	| SENT      |  1000 | 100%  |
	| DELIVERED |   950 | 95%   |
	| READ      |   800 | 84.2% |
	| REPLIED   |   150 | 18.8% |
	And conversion rates are calculated correctly

@p1 @positive
Scenario: View decision trail for specific send
	Given message send "Send-123" was reassigned 2 times
	And user is viewing send details
	When user clicks "View Decision Trail" button
	Then audit log entries are displayed in chronological order
	| timestamp           | decisionType        | reason                           |
	| 2026-01-27T10:00:00 | SEND_SCHEDULED      | Scheduled to Account-1           |
	| 2026-01-27T10:05:00 | SEND_FAILED         | FLOOD_WAIT error                 |
	| 2026-01-27T10:05:01 | ACCOUNT_QUARANTINED | Account-1 quarantined for 1 hour |
	| 2026-01-27T10:05:02 | SEND_REASSIGNED     | Reassigned to Account-2          |
	| 2026-01-27T10:10:00 | SEND_COMPLETED      | Successfully sent via Account-2  |

@p2 @positive
Scenario: View account health trends over time
	Given user is on Health Dashboard
	When user selects account "Account-1"
	Then health history is displayed as graph
	And graph shows healthScore over last 24 hours
	And error rate trends are visible
	And average latency is plotted

@p1 @positive
Scenario: Receive WebSocket notifications for campaign events
	Given user is viewing campaign "Active Campaign"
	And WebSocket connection is active
	When campaign status changes to "COMPLETED"
	Then WebSocket event "CAMPAIGN_COMPLETED" is received
	And UI updates immediately without page refresh
	And notification shows final statistics

# Block 7: Error Handling & Recovery
@p1 @positive @smoke
Scenario: Automatic retry on transient error
	Given message send is in "SENDING" status
	And account "Account-1" is being used
	When send fails with error "TIMEOUT"
	And error is classified as "TRANSIENT"
	Then send transitions back to "SCHEDULED" status
	And attemptCount is incremented
	And retry is scheduled after 30 seconds
	And audit log records "SEND_RETRIED" event

@p1 @positive
Scenario: Skip retry on fatal error USER_BLOCKED
	Given message send is being processed
	When send fails with error "USER_BLOCKED"
	And error is classified as "FATAL"
	Then send transitions to "FAILED" status
	And no retry is attempted
	And audit log records failure with code "USER_BLOCKED"
	And user can see failure reason in UI

@p1 @positive @smoke
Scenario: Quarantine account on FLOOD_WAIT error
	Given account "Account-1" is healthy
	When send fails with error "FLOOD_WAIT_3600"
	Then error is classified as "QUARANTINE" severity
	And account status changes to "QUARANTINE"
	And quarantineUntil is set to current time + 3600 seconds
	And all pending sends on this account are reassigned
	And audit log records "ACCOUNT_QUARANTINED"

@p1 @positive
Scenario: Reassign send to different account after retries exhausted
	Given message send has attempted 3 times via "Account-1"
	And all attempts failed with transient errors
	When maxAttempts is reached
	Then system finds alternative account "Account-2"
	And send is reassigned to "Account-2"
	And attemptCount is reset to 0
	And reassignmentCount is incremented
	And audit log records "ACCOUNT_REASSIGNED"

@p1 @positive
Scenario: Move send to Dead Letter Queue after max reassignments
	Given message send has been reassigned 3 times
	And all reassignments failed
	When send fails again
	And reassignmentCount >= 3
	Then send transitions to "FAILED" status
	And send is moved to Dead Letter Queue
	And audit log records "SEND_DLQ" with reason "Max reassignments exceeded"
	And user is notified about DLQ entry

@p2 @positive
Scenario: Rotate proxy on proxy connection error
	Given account "Account-1" is using proxy "Proxy-1"
	When send fails with error "SOCKS_CONNECTION_REFUSED"
	Then error is classified as "ACCOUNT_ISSUE" requiring proxy rotation
	And current proxy lease is released
	And new healthy proxy "Proxy-2" is assigned
	And send is retried with new proxy
	And audit log records "PROXY_ROTATED"

@p1 @positive
Scenario: User manually requeues failed send
	Given message send has status "FAILED"
	And send is in Dead Letter Queue
	And user is viewing send details
	When user clicks "Requeue" button
	And user confirms requeue action
	Then send status changes to "PENDING"
	And attemptCount and reassignmentCount are reset
	And send is scheduled for processing
	And audit log records manual requeue

@p2 @positive
Scenario: Bulk requeue all failed sends in campaign
	Given campaign "Failed Campaign" has 50 failed sends
	And user is viewing campaign details
	When user clicks "Requeue All Failed" button
	And user confirms bulk requeue
	Then all failed sends are reset to "PENDING"
	And sends are rescheduled for processing
	And bulk operation result shows success count

@p1 @positive
Scenario: Circuit breaker prevents overload on unhealthy account
	Given account "Account-1" has high error rate (>50%)
	And account health status is "UNHEALTHY"
	When system attempts to allocate sends
	Then "Account-1" is excluded from allocation
	And only healthy accounts are used
	And circuit breaker prevents further load on unhealthy account

@p2 @positive
Scenario: Account auto-recovery after quarantine period expires
	Given account "Account-1" is quarantined until "2026-01-27T15:00:00"
	And current time is "2026-01-27T15:00:01"
	When health check service runs
	Then account health status changes to "ACTIVE"
	And account becomes available for send allocation
	And audit log records "ACCOUNT_RECOVERED"




