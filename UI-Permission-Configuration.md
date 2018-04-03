## Control Who Sees What
With version 5.13.0 of dcm4chee-arc-light (Secured Version) we have build the possibility to control the visibility of some parts of the UI. If you don't want or don't need permission configuration, you can define some [super-user-role](https://github.com/dcm4che-dockerfiles/dcm4chee-arc-psql#super_user_role) and add that role to the user(s) in the Keycloak for the user that will use the UI.

## Permission Configuration
### Where to find the Permission Configuration in the UI
1. Go to `Menu -> Configuration`, then on Devices page, use Edit Device of `dcm4chee-arc` device.
2. Go to `Extensions` and Edit Extension of `Device Extension`, open the `Child Objects` block and click the (first) element (by default called `default`) on the drop-down of the `UI Configuration`, open `Child Objects` and there you can finde the `Permission` part.
### Editing Permissions
The combination of `UI Action` and `UI Action Parameter` in the Permission Attributes is defining the part in the UI where the permission should apply and the `Accepted User Role` attribute is defining the user roles that the combination is active. `UI Permission Name` is only some name that you can change as you wish. Her you can see a list of all combinations that are defined:
<table>
  <tr>
    <th>UI Action Value</th>
    <th>Valid UI Action Parameter Value</th>
    <th>Meaning</th>
  </tr>
  <tr>
    <td rowspan="2"><i>menu-studies</i></td>
    <td><i>visible</i></td>
    <td>Controls the Visibility of the Menu Point <b>Studies</b></td>
  </tr>
  <tr>
    <td><i>accessible</i></td>
    <td>Controls the Accessibility  of the Menu Point <b>Studies</b></td>
  </tr>
</table>