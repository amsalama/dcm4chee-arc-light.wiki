- Once archive is secured with Keycloak as [explained](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Installation-and-Configuration)
create Standalone Keycloak as Identity Provider in `dcm4che` realm. 

## Identity Provider Configuration

//TODO

## Mapper Configuration

1. Once you have added an identity provider in `dcm4che` realm in your Keycloak, you will
need to create `Mapper(s)` to assign roles to the users, authenticating themselves via Standalone Keycloak system, to be 
able to access and/or have modification rights on the archive. Go to the `Mappers` tab and click `Create`. 
2. Select `Hardcoded Role` from `Mapper Type` dropdown. 
3. For the `Role` field `Select Role` as `user`. Enter `Name` for your mapper and `Save`.
4. If you want users registered on standalone Keycloak system to also have admin rights, create a second mapper and repeat steps 2 and 3,
except `Select Role` as `admin`.


## Verification

Once the above configurations are done correctly, you will see button with name (that was used to create Keycloak Identity 
Provider) on the archive's login page. Login via Standalone Keycloak system to see the archive UI page. 

- Note that, if the user did not have the Email and First/Last name fields set in his/her profile in Standalone Keycloak 
system, the `Update Profile` page is seen when he/she authenticates with the user/password. This page shows the fields 
`Username`, `Email`, `First Name`, and `Last Name`. Once the fields are updated, user can proceed to see the archive UI page. 
- This is because by default when you created the Identity Provider, the `First Login Flow` is set as `first broker login`. 
- If one wishes to skip the `Update Profile` page shown to the user when he/she logs in, one may do so by going to 
`Authentication` in `dcm4che` realm. Select `First Broker Login`. The `Review Profile` is `Required`. Go to `Actions`, 
select `Config`. Default value for `Update Profile on First Login` is `missing`. Change it to `off` and `Save`.
