## Control Who Sees What
With version 5.13.0 of dcm4chee-arc-light (Secured Version) we have build the possibility to control the visibility of some parts of the UI. If you don't want or don't need permission configuration, you can define some [super-user-role](https://github.com/dcm4che-dockerfiles/dcm4chee-arc-psql#super_user_role) and add that role to the user(s) in the Keycloak for the user that will use the UI.

## Permission Configuration
### Where to find the Permission Configuration in the UI
1. Go to `Menu -> Configuration`, then on Devices page, use Edit Device of `dcm4chee-arc` device.
2. Go to `Extensions` and Edit Extension of `Device Extension`, open the `Child Objects` block and click the (first) element (by default called `default`) on the drop-down of the `UI Configuration`, open `Child Objects` and there you can finde the `Permission` part.
### Editing Permissions
The combination of `UI Action` and `UI Action Parameter` in the Permission Attributes is defining the part in the UI where the permission should apply, the `Accepted User Role` attribute is defining the user roles that the combination is active. `UI Permission Name` is only some name that you can change as you wish. Her you can see a list of all combinations that are defined:
<table>
  <tr>
    <th>UI Action Value</th>
    <th>Valid UI Action Parameter Value</th>
    <th>Meaning</th>
    <th>Current UI Permission Name</th>
  </tr>
  <tr>
    <td rowspan="2"><i>menu-studies</i></td>
    <td><i>visible</i></td>
    <td>Controls the Visibility of the Menu Point <b>Studies</b></td>
    <td>Menu - Studies</td>
  </tr>
  <tr>
    <td><i>accessible</i></td>
    <td>Controls the Accessibility  of the Menu Point <b>Studies</b></td>
<td>Menu - Studies</td>
  </tr>
<tr>
    <td rowspan="2">menu-lifecycle_management</td>
    <td>visible</td>
    <td></td>
    <td>Menu - Lifecycle Management</td>
</tr>
<tr>
    <td>accessible</td>
    <td></td>
    <td>Menu - Lifecycle Management</td>
</tr>
<tr>
    <td rowspan="2">menu-audit_record_repository</td>
    <td>accessible</td>
    <td></td>
    <td>Menu - Audit Record Repository</td>
</tr>
<tr>
    <td>visible</td>
    <td></td>
    <td>Menu - Audit Record Repository</td>
</tr>
<tr>
    <td rowspan="2">tab-monitoring->associations</td>
    <td>accessible</td>
    <td></td>
    <td>Tab - Monitoring Associations</td>
</tr>
    <td>visible</td>
    <td></td>
    <td>Tab - Monitoring Associations</td>
</tr>
<tr>
    <td rowspan="2">tab-monitoring->control</td>
    <td>accessible</td>
    <td></td>
    <td>Tab - Monitoring Control</td>
</tr>
<tr>
    <td>visible</td>
    <td></td>
    <td>Tab - Monitoring Control</td>
</tr>
<tr>
<td rowspan="2">tab-monitoring->export</td>
    <td>accessible</td>
    <td></td>
    <td>Tab - Monitoring Export</td>
</tr>
    <td>visible</td>
    <td></td>
    <td>Tab - Monitoring Export</td>
</tr>
<tr>
    <td rowspan="2">tab-monitoring->external_retrieve</td>
    <td>accessible</td>
    <td></td>
    <td>Tab - Monitoring External Retrieve</td>
</tr>
    <td>visible</td>
    <td></td>
    <td>Tab - Monitoring External Retrieve</td>
</tr>
<tr>
    <td rowspan="2">tab-monitoring->storage_commitments</td>
    <td>accessible</td>
    <td></td>
    <td>Tab - Monitoring Storage Commitments</td>
</tr>
<tr>
    <td>visible</td>
    <td></td>
    <td>Tab - Monitoring Storage Commitments</td>
</tr>
<tr>
    <td rowspan="2">tab-monitoring->storage_systems</td>
    <td>accessible</td>
    <td></td>
    <td>Tab - Monitoring Storage Systems</td>
</tr>
<tr>
    <td>visible</td>
    <td></td>
    <td>Tab - Monitoring Storage Systems</td>
</tr>
<tr>
    <td rowspan="2">tab-configuration->devices</td>
    <td>accessible</td>
    <td></td>
    <td>Tab - Configuration Devices</td>
</tr>
<tr>
    <td>visible</td>
    <td></td>
    <td>Tab - Configuration Devices</td>
</tr>
<tr>
    <td rowspan="2">tab-configuration->ae_list</td>
    <td>accessible</td>
    <td></td>
    <td>Tab - Configuration Ae List</td>
</tr>
<tr>
    <td>visible</td>
    <td></td>
    <td>Tab - Configuration Ae List</td>
</tr>
<tr>
    <td rowspan="2">tab-configuration->hl7_applications</td>
    <td>accessible</td>
    <td></td>
    <td>Tab - Configuration Hl7 Applications</td>
</tr>
<tr>
    <td>visible</td>
    <td></td>
    <td>Tab - Configuration Hl7 Applications</td>
</tr>
<tr>
    <td rowspan="2">tab-monitoring->queues</td>
    <td>accessible</td>
    <td></td>
    <td>Tab - Monitoring Queues</td>
</tr>
<tr>
    <td>visible</td>
    <td></td>
    <td>Tab - Monitoring Queues</td>
</tr>
<tr>
    <td>action-devicelist-device_configuration</td>
    <td>accessible</td>
    <td></td>
    <td>Action - Device Configuration</td>
</tr>
<tr>
    <td>menu-configuration</td>
    <td>visible</td>
    <td></td>
    <td>Menu - Configuration</td>
</tr>
<tr>
    <td>action-studies-more_function</td>
    <td>visible</td>
    <td></td>
    <td>Action - Studies - More Function</td>
</tr>
<tr>
    <td>action-studies-viewer</td>
    <td>visible</td>
    <td></td>
    <td>Action - Studies - Open Viewer</td>
</tr>
<tr>
    <td>action-studies-study</td>
    <td>edit</td>
    <td></td>
    <td>Action - Studies - Edit study</td>
</tr>
<tr>
    <td>action-studies-study</td>
    <td>upload</td>
    <td></td>
    <td>Action - Studies - Upload File in study</td>
</tr>
<tr>
    <td>action-studies-verify_storage_commitment</td>
    <td>visible</td>
    <td></td>
    <td>Action - Studies - Verify Storage Commitment</td>
</tr>
<tr>
    <td>action-studies-download</td>
    <td>visible</td>
    <td></td>
    <td>Action - Studies - Delete study</td>
</tr>
<tr>
    <td>action-studies-restore_study</td>
    <td>visible</td>
    <td></td>
    <td>Action - Studies - Restore Study</td>
</tr>
<tr>
    <td>action-studies-copy_merge_move</td>
    <td>visible</td>
    <td></td>
    <td>Action - Studies - Copy Merge Move</td>
</tr>
<tr>
    <td>action-studies-patient</td>
    <td>edit</td>
    <td></td>
    <td>Action - Studies - Edit Patient</td>
</tr>
<tr>
    <td>action-studies-mwl</td>
    <td>create</td>
    <td></td>
    <td>Action - Studies - Create MWL</td>
</tr>
<tr>
    <td>action-studies-patient</td>
    <td>delete</td>
    <td></td>
    <td>Action - Studies - Delete Patient</td>
</tr>
<tr>
    <td>action-studies-study</td>
    <td>export</td>
    <td></td>
    <td>Action - Studies - Export study</td>
</tr>
<tr>
    <td>action-studies-study</td>
    <td>reject</td>
    <td></td>
    <td>Action - Studies - Reject study</td>
</tr>
<tr>
    <td>action-studies-study</td>
    <td>restore</td>
    <td></td>
    <td>Action - Studies - Restore study</td>
</tr>
<tr>
    <td>action-studies-serie</td>
    <td>visible</td>
    <td></td>
    <td>Action - Studies - Show Series</td>
</tr>
<tr>
    <td>action-studies-serie</td>
    <td>export</td>
    <td></td>
    <td>Action - Studies - Export Series</td>
</tr>
<tr>
    <td>action-studies-serie</td>
    <td>reject</td>
    <td></td>
    <td>Action - Studies - Reject Series</td>
</tr>
<tr>
    <td>action-studies-serie</td>
    <td>restore</td>
    <td></td>
    <td>Action - Studies - Restore Series</td>
</tr>
<tr>
    <td>action-studies-instance</td>
    <td>export</td>
    <td></td>
    <td>Action - Studies - Export Instance</td>
</tr>
<tr>
    <td>action-studies-serie</td>
    <td>reject</td>
    <td></td>
    <td>Action - Studies - Reject Instance</td>
</tr>
<tr>
<td>action-studies-instance</td>
    <td>restore</td>
    <td></td>
    <td>Action - Studies - Restore Instance</td>
</tr>
<tr>
    <td>action-studies-mwl</td>
    <td>upload</td>
    <td></td>
    <td>Action - Studies - Edit MWL</td>
</tr>
<tr>
    <td>action-studies-mwl</td>
    <td>delete</td>
    <td></td>
    <td>Action - Studies - Delete MWL</td>
</tr>
<tr>
    <td>action-monitoring->queues-all_action</td>
    <td>visible</td>
    <td></td>
    <td>Action - Monitoring Queues All Actions</td>
</tr>
<tr>
    <td>action-monitoring->queues-single_action</td>
    <td>visible</td>
    <td></td>
    <td>Action - Monitoring Queues Single Actions</td>
</tr>
<tr>
    <td>action-monitoring->export-all_action</td>
    <td>visible</td>
    <td></td>
    <td>Action - Monitoring Export All Actions</td>
</tr>
<tr>
    <td>action-monitoring->export-single_action</td>
    <td>visible</td>
    <td></td>
    <td>Action - Monitoring Export Single Action</td>
</tr>
<tr>
    <td>action-monitoring->external_retrieve-all_action</td>
    <td>visible</td>
    <td></td>
    <td>Action - Monitoring - External Retrieve All Actions</td>
</tr>
<tr>
    <td>action-monitoring->external_retrieve-single_action</td>
    <td>visible</td>
    <td></td>
    <td>Action - Monitoring - External Retrieve Single Action</td>
</tr>
<tr>
    <td>action-devicelist-device_configuration</td>
    <td>visible</td>
    <td></td>
    <td>Action - Device Config Actions</td>
</tr>
<tr>
    <td>action-studies-count</td>
    <td>visible</td>
    <td></td>
    <td>Action - Studies - Count</td>
</tr>
<tr>
    <td>action-studies-size</td>
    <td>visible</td>
    <td></td>
    <td>Action - Studies - Size</td>
</tr>
<tr>
    <td>menu-monitoring</td>
    <td>visible</td>
    <td></td>
    <td>Menu - Monitoring</td>
</tr>
<tr>
<td rowspan="2">menu-dashboard</td>
    <td>accessible</td>
    <td></td>
    <td>Menu - dashboard</td>
</tr>
    <td>visible</td>
    <td></td>
    <td>Menu - dashboard</td>
</tr>
<tr>
<td rowspan="2">tab-move_data->retrieve</td>
    <td>accessible</td>
    <td></td>
    <td>Tab - Move Data Retrieve</td>
</tr>
    <td>visible</td>
    <td></td>
    <td>Tab - Move Data Retrieve</td>
</tr>
<tr>
<td rowspan="2">tab-move_data->export</td>
    <td>accessible</td>
    <td></td>
    <td>Tab - Move Data Export</td>
</tr>
    <td>visible</td>
    <td></td>
    <td>Tab - Move Data Export</td>
</tr>
<tr>
<td rowspan="2">tab-statistics->statistics</td>
    <td>accessible</td>
    <td></td>
    <td>Tab - Statistics</td>
</tr>
    <td>visible</td>
    <td></td>
    <td>Tab - Statistics</td>
</tr>
<tr>
    <td rowspan="2">tab-statistics->studies-stored</td>
    <td>accessible</td>
    <td></td>
    <td>Tab - Statistics Studies Stored</td>
</tr>
<tr>
    <td>visible</td>
    <td></td>
    <td>Tab - Statistics Studies Stored</td>
</tr>
<tr>
    <td>tab-correct_data->diff</td>
    <td>accessible</td>
    <td></td>
    <td>Tab - Correct Data Diff</td>
</tr>
<tr>
    <td>menu-correct_data</td>
    <td>visible</td>
    <td></td>
    <td>Menu - Correct Data</td>
</tr>
<tr>
    <td>menu-move_data</td>
    <td>visible</td>
    <td></td>
    <td>Menu - Move Data</td>
</tr>
<tr>
    <td>menu-statistics</td>
    <td>visible</td>
    <td></td>
    <td>Menu - Statistics</td>
</tr>
</table>