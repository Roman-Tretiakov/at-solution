@JN @MenoraTrading @Authorization @MEN-15 @PasswordEntryPage
Feature: Password entry page
As a user of Menora-Trading web app  
I want to log in using the Password entry page  
So that I can access the admin functionalities  

@p1 @positive @smoke
Scenario: Successful login with valid credentials
	Given User is on the password entry page
	When User enters a valid email address
	And User enters a valid password
	And User clicks the Continue button
	Then User is successfully logged into the system

@p1 @negative
Scenario: Invalid login/password combination
	Given User is on the password entry page
	When User enters a valid email address
	And User enters an incorrect password
	And User clicks the Continue button
	Then An error message "Incorrect login/password combination" is displayed

@p1 @negative
Scenario: Attempt to submit empty fields
	Given User is on the password entry page
	When User leaves the email and password fields empty
	And User clicks the Continue button
	Then An error message "Email and password are required" is displayed

@p1 @negative
Scenario: Invalid email format
	Given User is on the password entry page
	When User enters an email without "@"
	And User enters a password
	And User clicks the Continue button
	Then An error message "Invalid email format" is displayed

@p2 @negative
Scenario: Long password input
	Given User is on the password entry page
	When User enters a valid email address
	And User enters a password longer than the maximum limit
	And User clicks the Continue button
	Then An error message "Password too long" is displayed

@p2 @negative
Scenario: Short password input
	Given User is on the password entry page
	When User enters a valid email address
	And User enters a password shorter than the minimum limit
	And User clicks the Continue button
	Then An error message "Password too short" is displayed

@p2 @positive
Scenario: Special characters in password
	Given User is on the password entry page
	When User enters a valid email address
	And User enters a password with special characters
	And User clicks the Continue button
	Then User is successfully logged into the system

@p2 @negative
Scenario: Password recovery using Forgot Password link
	Given User is on the password entry page
	When User clicks on the Forgot Password link
	Then User is taken to the password recovery page

@p2 @negative
Scenario: Partial form submission
	Given User is on the password entry page
	When User enters a valid email address
	And User leaves the password field empty
	And User clicks the Continue button
	Then An error message "Password is required" is displayed

@p2 @negative
Scenario: Connection error during form submission
	Given User is on the password entry page
	When User enters a valid email and password
	And User clicks the Continue button
	And There is a connection error
	Then An error message "Connection error, please try again later" is displayed

@p3 @negative
Scenario: No JavaScript support
	Given User is on the password entry page without JavaScript
	When User attempts to enter email and password
	Then An error message "JavaScript is required for this page" is displayed

@p3 @negative
Scenario: Multi-account login attempt
	Given User is on the password entry page
	When User logs in with multiple accounts on the same device
	Then Only one session is active, and others are logged out

@p3 @negative
Scenario: Authorization with a blocked account
	Given User is on the password entry page
	When User enters credentials for a blocked account
	And User clicks the Continue button
	Then An error message "Account is blocked" is displayed

@p3 @negative
Scenario: Access with non-activated account
	Given User is on the password entry page
	When User enters credentials for a non-activated account
	And User clicks the Continue button
	Then An error message "Account not activated" is displayed

@p2 @negative
Scenario: Security threats
	Given User is on the password entry page
	When User attempts SQL injection in the email field
	Then An error message "Invalid input" is displayed
	And The system logs the attempt

@p2 @negative
Scenario: Browser compatibility
	Given User is on the password entry page
	When User accesses the page using different browsers
	Then The form should display and function correctly

@p3 @negative
Scenario: Multiple failed login attempts
	Given User is on the password entry page
	When User enters incorrect credentials multiple times
	Then The account is temporarily locked
	And An error message "Too many failed attempts, try again later" is displayed

@p3 @negative
Scenario: Server error handling
	Given User is on the password entry page
	When User submits the form
	And Server returns an error
	Then An error message "Server error, please try again later" is displayed

@p3 @negative
Scenario: Buffer overflow attempt
	Given User is on the password entry page
	When User enters a very large input in the email field
	Then An error message "Input too large" is displayed

@p3 @negative
Scenario: Handling spaces in input
	Given User is on the password entry page
	When User enters a valid email with leading or trailing spaces
	And User enters a valid password
	And User clicks the Continue button
	Then Spaces are trimmed from the email field

@p3 @positive
Scenario: Support for different languages
	Given User is on the password entry page
	When User enters email and password in different languages
	And User clicks the Continue button
	Then User is successfully logged into the system

@p3 @positive
Scenario: Interaction with browser autofill
	Given User is on the password entry page
	When Browser autofills the email and password fields
	And User clicks the Continue button
	Then User is successfully logged into the system

@p3 @negative
Scenario: Changing data after submission
	Given User is on the password entry page
	When User enters valid credentials
	And User clicks the Continue button
	And User attempts to change data during authentication
	Then Changes are not accepted until the process is complete

@p3 @negative
Scenario: CAPTCHA validation (if applicable)
	Given User is on the password entry page
	When CAPTCHA is displayed
	And User completes the CAPTCHA
	And User enters valid credentials
	And User clicks the Continue button
	Then User is successfully logged into the system

@p3 @positive
Scenario: Session persistence
	Given User is on the password entry page
	When User logs in successfully
	Then User session is maintained until logout

@p3 @positive
Scenario: Session restoration
	Given User is logged in
	When User logs out and logs back in
	Then User session is restored

@p3 @negative
Scenario: Slow connection response
	Given User is on the password entry page
	When User submits the form with slow internet connection
	Then A loading indicator is displayed
	And User is informed of any delays

@p3 @negative
Scenario: Case sensitivity in password
	Given User is on the password entry page
	When User enters a password with different letter casing
	Then The system treats passwords as case-sensitive

@p3 @positive
Scenario: Accessibility compliance
	Given User is on the password entry page
	When User navigates the form using accessibility tools
	Then All elements should be accessible

@p3 @positive
Scenario: Autofocus on first form element
	Given User is on the password entry page
	Then The email field is automatically focused

@p3 @positive
Scenario: Loading indicator display
	Given User is on the password entry page
	When User submits the form
	Then A loading indicator is displayed until a response is received

@p3 @negative
Scenario: Informative error messages
	Given User is on the password entry page
	When User enters incorrect credentials
	Then An informative error message is displayed

@p3 @positive
Scenario: Return to login page after error
	Given User is on the password entry page
	When User encounters an error
	Then User remains on the login page for correction

@p3 @positive
Scenario: Responsive design
	Given User is on the password entry page
	When User resizes the browser window
	Then The form adjusts to fit the screen size

@p3 @negative
Scenario: Prevent form resubmission
	Given User is on the password entry page
	When User clicks the Continue button
	Then The button is disabled until a response is received

@p3 @negative
Scenario: Cache data protection
	Given User is on the password entry page
	When User submits the form
	Then Sensitive data is not stored in the browser cache

@p3 @negative
Scenario: Keyboard event blocking
	Given User is on the password entry page
	When User attempts to block keyboard events
	Then The system handles inputs correctly

@p3 @negative
Scenario: Page refresh during authorization
	Given User is on the password entry page
	When User refreshes the page during login
	Then The form resets and login attempt is not processed

@p3 @positive
Scenario: Font scaling impact
	Given User is on the password entry page
	When User changes the font scale
	Then The form elements remain correctly visible

@p3 @positive
Scenario: Mobile device behavior
	Given User is on the password entry page
	When User accesses the page using a mobile device
	Then The form functions correctly on mobile