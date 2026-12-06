# MyChautari review notes

Paste the block below into App Store Connect (App Review Information > Notes) and into the Play Console app access instructions. Fill in every `<...>` first.

```text
1. SCREEN RECORDING
Demo video URL: <link to a recording made on a real device>
The recording shows: app launch, browsing and searching ads, sign up (with the
terms checkbox), posting an ad (with the location permission prompt), contacting
a poster, reporting an ad, blocking a user, unblocking from Blocked users, and
deleting the account from Profile > Delete account.

2. APP PURPOSE
MyChautari is a free classifieds board for the Nepali community in Australia:
rooms and share houses, jobs, and items to buy and sell. Members post ads and
contact each other by message, email, phone or WhatsApp.

3. ACCESS INSTRUCTIONS AND TEST CREDENTIALS
Browsing works without an account. To post or report:
1. Open the drawer and tap Login.
2. Sign in with the account below.
3. Tap "Post an ad" to create a listing.
4. Open any ad, then use the flag icon to report it or block the poster.
5. Profile > Blocked users lists blocked members. Profile > Delete account
   deletes the account after the password is entered.
Test account username: <reviewer email>
Test account password: <password>
This account has two-factor authentication off and stays active until <date at least two weeks away>.

4. EXTERNAL SERVICES
Our Laravel API at https://mychautari.net / accounts, ads, messages
Google Maps Platform / map display and address lookup when posting an ad
Pusher Channels / in-app notifications
Email and SMS provider / verification codes

5. CONTENT MODERATION
Users must accept the Terms of Use (zero tolerance for objectionable content
and abusive users) before they can sign up. Every ad and profile has Report and
Block actions. Reports go to an admin queue and are acted on within 24 hours.
Terms: https://mychautari.net/terms
Privacy: https://mychautari.net/privacy-policy
Support: https://mychautari.net/support

6. PURCHASES
The app sells nothing. Posting ads is free, and there are no in-app purchases.

7. REGIONAL DIFFERENCES
The app works the same in every region. It is aimed at users in Australia.
```
