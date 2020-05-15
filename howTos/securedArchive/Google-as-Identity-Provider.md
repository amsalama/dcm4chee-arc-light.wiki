- [Secure Archive with Keycloak](Secure-Archive-UI-and-RESTful-Services-using-Keycloak) and verify [Google's certificate CA 
in JDK Truststore](#googles-certificate-ca-in-jdk-truststore). Create [Google as Identity Provider](https://www.keycloak.org/docs/latest/server_admin/#google) 
in `dcm4che` realm. 
- Please follow the steps exactly as mentioned in the link above. The only difference is that you create 
the identity provider in `dcm4che` realm instead of `master` realm. Except for `Client ID` and `Client Secret`, that one 
gets from Google, remaining field values are unchanged and set to defaults.

## Google's certificate CA in JDK Truststore

- Go to Google's website and download the PEM certificate from `View Page Info -> Security -> View Certificate -> Global Sign`.
- JDK 11 onwards, Google Trust Services GlobalSign is part of the default set of root Certification Authority (CA) 
  certificates. Verify the CA is available in JDK truststore. 
    ````
    keytool -list -v -keystore /usr/lib/jvm/java-13-oracle/lib/security/cacerts
    ````

    ````
    Alias name: debian:globalsign_ecc_root_ca_-_r4.pem
    Creation date: May 14, 2019
    Entry type: trustedCertEntry
    
    Owner: CN=GlobalSign, O=GlobalSign, OU=GlobalSign ECC Root CA - R4
    Issuer: CN=GlobalSign, O=GlobalSign, OU=GlobalSign ECC Root CA - R4
    Serial number: 2a38a41c960a04de42b228a50be8349802
    Valid from: Tue Nov 13 01:00:00 CET 2012 until: Tue Jan 19 04:14:07 CET 2038
    Certificate fingerprints:
    	 SHA1: 69:69:56:2E:40:80:F4:24:A1:E7:19:9F:14:BA:F3:EE:58:AB:6A:BB
    	 SHA256: BE:C9:49:11:C2:95:56:76:DB:6C:0A:55:09:86:D7:6E:3B:A0:05:66:7C:44:2C:97:62:B4:FB:B7:73:DE:22:8C
    Signature algorithm name: SHA256withECDSA
    Subject Public Key Algorithm: 256-bit EC (secp256r1) key
    Version: 3
    
    Extensions: 
    
    #1: ObjectId: 2.5.29.19 Criticality=true
    BasicConstraints:[
      CA:true
      PathLen:2147483647
    ]
    
    #2: ObjectId: 2.5.29.15 Criticality=true
    KeyUsage [
      Key_CertSign
      Crl_Sign
    ]
    
    #3: ObjectId: 2.5.29.14 Criticality=false
    SubjectKeyIdentifier [
    KeyIdentifier [
    0000: 54 B0 7B AD 45 B8 E2 40   7F FB 0A 6E FB BE 33 C9  T...E..@...n..3.
    0010: 3C A3 84 D5                                        <...
    ]
    ]
    ````
- If this is not available or one has an older JDK version, add Google's CA in the JDK truststore
    ````
    sudo -i
    cat /Downloads/www-google-com.pem >> /usr/lib/jvm/<JDKOlderThan11>/lib/security/cacerts
    exit
    ````

## Mapper Configuration

1. Once you have added your project in Google and added an identity provider in `dcm4che` realm in your Keycloak, you will
need to create `Mapper(s)` to assign roles to the users, authenticating themselves via Google, to be able to access and/or 
have modification rights on the archive. Go to the `Mappers` tab and click `Create`. 
2. Select `Hardcoded Role` from `Mapper Type` dropdown. 
3. For the `Role` field `Select Role` as `user`. Enter `Name` for your mapper and `Save`.
4. (Optional, not recommended) If you want users authenticated via Google to also have admin rights, create a second mapper 
and repeat steps 2 and 3, except `Select Role` as `admin`.
5. Alternatively, if you want certain specific Google users to have admin rights, then logon to Keycloak admin console 
using one of the existing users have administration rights and manually map the admin role to specific Google user(s)

## Update Password on First Logon

By default, when a Google user logs in for the first time, Keycloak checks in its database and creates a unique user for it.
On subsequent logins Keycloak links the user ID to the Google user. 
Once logged in to archive UI, any user (including Google users) have an option to Edit Account in Keycloak. This also 
allows them to update their passwords. In case of Google user, since the authentication always happens via Google, Keycloak 
has no password stored for the user in its database (or LDAP, if User Federation is configured). This implies that a 
Google user logged in to archive UI can't update password as there is no previous existing password for this user.

To enable users logging in via Google to update their password, login to Keycloak admin console and go to 
`Authentication -> Flows -> First Broker Login -> Create User If Unique(create unique user config) -> Actions (Config) -> 
Require Password Update After Registration -> ON` and Save.

By doing this, not only can the Google users update their passwords using `Edit Account` from Archive UI, but also allows 
them to directly login with their Google email ID and this password (available now in Keycloak db or LDAP), without having 
the need to authenticate via Google Identity Provider), on subsequent logins to archive UI.

## Verification

Access archive UI and use Google for logins.

Note : Post login flow by entering Google email ID and password, Keycloak displays
- `Update Profile` page, if the user did not have the First/Last name fields set in Google profile. 
This page shows the fields `Username`, `Email`, `First Name`, and `Last Name`. On updating the fields, user can proceed 
to the archive UI page. If `Update Profile` shall be skipped, login to Keycloak admin console and go to 
`Authentication -> Flows -> First Broker Login -> Review Profile(review profile config) -> Actions (Config) -> 
Update Profile on First Login -> OFF` and Save.
- `Update Password` page, if [Update Password on First Logon](#update-password-on-first-logon) is configured. Update password 
in order to directly login to archive UI next time using your Google ID and this password (without authenticating via 
Google)