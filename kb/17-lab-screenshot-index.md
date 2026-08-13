# 17 — Lab Screenshot Index (298 images)

**Why this exists:** the practical .docx files contain 298 screenshots holding settings that appear
**nowhere in the extracted text**. A mock EST MCQ (VPN client authentication protocol) was answerable
*only* from one of them, and the intuitive guess was wrong.

**How to use during the exam:** grep this file for the setting/console named in the question, then:
```powershell
& "tools\Extract-LabImages.ps1" -Docx "_source\<doc>" -Match "<caption words>"
# then Read the extracted .png from the -OutDir it prints
```
Captions are the nearest preceding sentence in the lab document.

## `smw_pract1_2627 (3).docx`

| Image | Caption (preceding text) |
|---|---|
| `image1.png` | Refer to the following to complete the configuration guided the New Scope Wizard. |
| `image2.png` | Refer to the following to complete the configuration guided the New Scope Wizard. |
| `image3.png` | (The IP address range needs to be adjusted to match your VMNet NAT segment settings) |
| `image4.png` | Also takes the default settings until the Router (Default Gateway) screen: You must enter ... |
| `image5.png` | In the Domain Name and DNS Servers screen. Double check if the domain name and DNS server ... |
| `image6.png` | You can skip the next WINS Servers screen and reach the following Activate Scope screen: Y... |
| `image7.png` | You may now verify your scope configuration at the DHCP Manager Console: |
| `image8.png` | Update your computer name as client. Select Domain. Enter your domain name, e.g., smw.soc.... |
| `image9.png` | Lab 1-7: Using Best Practices Analyzer (BPA) to check your Domain Controller (Estimated 15... |
| `image10.png` | Please put some effort into this exercise. To fix at least one or two issues. |
| `image11.png` | After you resolve the first warning issue and rerun the process, the report shows: |
| `image12.png` | Look at the Overview pane. Which Firewall profile is currently active? |
| `image13.png` | Click Raise Domain Functional Level. |
| `image14.png` | Click Raise Forest Functional Level. |
| `image15.png` | Follow the example as shown in the picture below. |
| `image16.png` | Move the User1 and Staff1 user account objects, and your Windows 10 computer object into s... |
| `image17.jpeg` | Click the box for Reset user passwords and force password change at next logon, as shown i... |

## `smw_pract2_2627 (1).docx`

| Image | Caption (preceding text) |
|---|---|
| `image1.png` | You can find the information at https://root-servers.org/ |
| `image2.png` | Click on the Copy from Sever button. |
| `image3.png` | Click on the Copy from Sever button. |
| `image4.png` | In the right-hand pane, double-click on Root Hints. A list of the root nameservers used in... |
| `image5.png` | Type the IP address of client and press enter. There will be an error message as no revers... |
| `image6.png` | Using the DNS manager On the Domain Controller, create a new Reverse Lookup Zone. Right cl... |
| `image7.png` | You need to key in the correct Network ID (i.e., The First 3 bytes of your network segment... |
| `image8.gif` | On the Domain Controller, in DNS, under Forward Lookup Zone, click on your domain name. In... |
| `image9.png` | Redo the step 8-11/8-12, you should see some difference. Now your DNS server can perform r... |
| `image10.png` | locadmin / 1qwer$#@! |
| `image11.png` | Proceed to change your server’s name and join the domain. When being prompt for the Authen... |
| `image12.png` | Mgr1, Staff1, and User1 |
| `image13.png` | In fact, you should avoid using locadmin account to login to this server. As locadmin rema... |
| `image14.png` | Navigate to C:\Users\Public to start this exercise. Create a folder called Test plus your ... |
| `image15.emf` | For example, we can summarize the 2-3e group assignment configuration in the following dia... |
| `image16.png` | Navigate to This PC -&gt; Documents and create a new folder with the name DocumentXX (XX i... |
| `image17.png` | (You will be prompted by the Administrator credential to complete this sharing operation. ... |
| `image18.png` | Access the Shared folder. \\YourServer1\Users\User1\Documents\DocumentXX test that Mgr1 ca... |
| `image19.png` | The goal is to publish the shared folder(s) you have created in the previous exercises via... |
| `image20.png` | In the Win 10, under the Network Node of the File Explorer, try to locate the shared folde... |
| `image21.png` | $myObj::GetCurrentDomain() |
| `image22.png` | Execute Get-ADUser -Filter * to retrieve a list of all the domain user accounts. |
| `image23.png` | Execute Get-ADComputer -Filter * to retrieve a list of all the domain computer objects. |
| `image24.gif` | 4000020000Server1 is in the MemberServerOU |

## `smw_pract3_2627 (1).docx`

| Image | Caption (preceding text) |
|---|---|
| `image1.png` | On Server1, login as the Domain Administrator, install the IIS (Web Server). |
| `image2.png` | Take all the default services but ensure you have selected Windows Authentication under th... |
| `image3.png` | If your Window Server 2019 computer name is server1 |
| `image4.png` | This is my website! |
| `image5.png` | Add a virtual directory that points to the Physical path C:\MyWebsite to your Default Web ... |
| `image6.png` | Start Internet Explorer and browse to http://127.0.0.1/webdoc. You will see your index.htm... |
| `image7.png` | Try to browse this new htm file using the full path: http://&lt;your server1 name&gt;/use... |
| `image8.png` | Try to only access to http://&lt;server&gt;/userlist : You may get the following error mes... |
| `image9.png` | Explore on your own to enable Directory Browsing feature for the userlist folder let the u... |
| `image10.png` | Hint: On Server1, go to Server Manager. Under Roles Summary, click on Web Server-&gt;Secur... |
| `image11.png` | Go to Server Manager. Under Roles Summary, click on Web Server. In the right-hand side pan... |
| `image12.png` | Under Security, enable the Basic Authentication and Windows Authentication options. Click ... |
| `image13.png` | In IIS Manager, expand Webdoc. Select the admin folder. In the middle pane, double click o... |
| `image14.png` | Number of previous logons to cache: set to 5 (see following diagram) |
| `image15.png` | Right-click on the MemberServerOU and choose Link an Existing GPO. (See following diagram) |
| `image16.png` | On Server1, log off. Press Control-Alt-Del. Does the logon title and message appear? |
| `image17.gif` | Login to Server1 as Mgr1. Go to the VMware settings, select Network Adapter, uncheck "Conn... |
| `image18.png` | Set the “Interactive Logon: Display user information when the session is locked” property ... |
| `image19.png` | At the Lock screen, do you see the user information has been removed? (See following diagr... |
| `image20.png` | Right-click on MemberServerOU and choose Block Inheritance. (You will see the OU icon chan... |
| `image21.gif` | Right-click on Default Domain Policy and choose Enforced. (See following diagram) |
| `image22.png` | (no caption - decorative or continuation) |
| `image23.png` | Using the GPMC, apply the newly created WMI Filter to the DisableUSBWin10GPO (in the Scope... |
| `image24.png` | On Win 2019, start a command prompt or PowerShell with Administrator right, run the GPRESU... |
| `image25.png` | Policies-&gt;Administrative Templates-&gt;System-&gt;Removable Storage Access-&gt;Deny wri... |
| `image26.png` | The Group Policy Results for user Mgr1 on Server1 will look something like this. |
| `image27.png` | In the Group Policy Management Editor navigate to Password Policy |

## `smw_pract4_part1 (2).docx`

| Image | Caption (preceding text) |
|---|---|
| `image1.png` | However, you may encounter some issues as it is not allowed to have machines with the same... |
| `image2.png` | Run the sysprep application using administrator privilege: |
| `image3.png` | (no caption - decorative or continuation) |
| `image4.png` | (no caption - decorative or continuation) |
| `image5.png` | (no caption - decorative or continuation) |
| `image5.png` | (no caption - decorative or continuation) |
| `image6.png` | On Server2, login as Local Admin. Start Server Manager and try to add in a new Role – Wind... |
| `image7.png` | Take note of what are the required additional roles and features (including web server IIS... |
| `image8.png` | The Wizard will refresh the Select Server Roles screen, and you may Click Next to accept a... |
| `image9.png` | When the Content location selection appears (see following diagram). Carefully read the de... |
| `image10.png` | The wizard will then proceed to first install the dependent roles and features followed by... |
| `image11.png` | Once the installation is completed, the system will display an 'alert' notification that p... |
| `image12.png` | Eventually, you will see the Windows Server Update Services appear at the left pane of the... |
| `image13.png` | At the initial run of the WSUS management console, the Configuration Wizard will pop up au... |
| `image14.png` | When asked to Choose Update Source (or Upstream Server), leave the default “Synchronize fr... |
| `image15.png` | For Language choose the 'English' only to conserve storage requirement. |
| `image16.png` | For Products and Classifications, try to make a sensible choice to only include minimum se... |
| `image17.png` | For Products and Classifications, try to make a sensible choice to only include minimum se... |
| `image18.png` | For Synchronization Schedule, take the default setting of 'Synchronize manually', as we ar... |
| `image19.png` | After all the basic configuration is completed, you may trigger the first Synchronizations... |
| `image20.png` | The middle pane of the Synchronization menu will show the task that is currently running. ... |
| `image21.png` | The synchronization is downloading updates for Windows 2019. It may take about 5 to 10 min... |
| `image22.png` | In WSUS Console, click on Synchronizations in the left pane. In the middle pane, select th... |
| `image5.png` | You will now create a Group Policy for your Windows Server 2019 (Server 1 you have set up ... |
| `image4.png` | You will now create a Group Policy for your Windows Server 2019 (Server 1 you have set up ... |
| `image5.png` | You will now create a Group Policy for your Windows Server 2019 (Server 1 you have set up ... |
| `image23.png` | On the Domain Controller, use Active Directory Users and Computers, verify if there is an ... |
| `image24.png` | For Name, enter “WSUS_Policy”. Click OK. |
| `image25.png` | Expand the MemberServerOU. Right-click on WSUS_Policy and choose Edit. |
| `image26.png` | Tick the Check box of Install during automatic maintenance. |
| `image27.png` | Double-click “Specify Intranet Microsoft Update Service Location”. |
| `image28.png` | Click Enabled. Type “http://Server2:8530” for both the “intranet update service for detect... |
| `image29.png` | Here is sample session of the getting a gpresult.txt by gpresult /r /v command: |
| `image30.png` | Click on the Check for updates button at the popup. |
| `image31.png` | What you should be getting will be like the following: |
| `image32.png` | In case you have encountered Error message after applying the “Check for Updates”: |
| `image33.png` | At the Setting &gt;&gt; Update and Security, click on the troubleshoot at the left pane. A... |
| `image34.png` | 020000Your server 2019 computer name should appear |
| `image5.png` | 369506515875417004534290Updates approved for the Test Group first for testing. |
| `image4.png` | 020000Updates approved for the Test Group first for testing. |
| `image4.png` | 020000Updates approved for the Test Group first for testing. |
| `image35.png` | Select WinTestGroup and click OK. |
| `image5.png` | 411988086360103060532385001426210858520Test Group |
| `image4.png` | 020000Test Group |
| `image4.png` | 020000Test Group |
| `image36.png` | 3457575698500028371805905500-23812574612500 |
| `image37.png` | Change the Approval dropdown to Approved. Click Refresh. You will see the approved update ... |
| `image38.png` | Do a manual synchronization Now (See the following diagram): |
| `image39.png` | On Server2, in WSUS console, expand Computers, All Computers. Click on WinTestGroup. Right... |

## `smw_pract4_part2.docx`

| Image | Caption (preceding text) |
|---|---|
| `image1.png` | 8013703175PDC |
| `image1.png` | 8013703175PDC |
| `image2.png` | Preferred DNS: _______________ |
| `image3.png` | Start the Server Manager and select 'Add roles and features'. |
| `image4.png` | Select the Role-based or feature-based installation and proceed. |
| `image5.png` | When you are at the Select sever roles page, select the 'Active Directory Certificate Serv... |
| `image6.png` | When you are prompted to select the Role Services, choose the 'Certification Authority’, ‘... |
| `image7.png` | On the Web Server (IIS) Role services page, you may enable the Basic Authentication and Ce... |
| `image8.png` | After reviewing all the roles/features settings, check the Restart the destination server ... |
| `image9.png` | At Sever Manager &gt; AD CS Menu: |
| `image10.png` | Navigate to the AD CS Configuration menu for the post-deployment configuration of the Cert... |
| `image11.png` | 00Account with Enterprise Admin and Domain Admin Right |
| `image12.png` | (* To configure one role at a time can help you better visualize the configuration require... |
| `image13.png` | Use the following setting at the Cryptography page. |
| `image14.png` | You will then click the Configure button on the confirmation page. |
| `image15.png` | Enter Yes when the pop-up dialog prompting you to configure the remaining Role Services: Y... |
| `image16.png` | Select the next role service and proceed: |
| `image17.png` | Repeat the above to configure the next role service, 'Online Responder': |
| `image18.png` | Login to Domain Controller and edit your Default Domain Policy GPO. |
| `image19.png` | Edit your Default Domain Policy GPO. |
| `image20.png` | Navigate to Computer Configuration – Policies - Windows Settings - Security Settings - Pub... |
| `image21.png` | It will start a wizard to complete the setting. |
| `image22.png` | Click Finish to confirm. |
| `image23.png` | (no caption - decorative or continuation) |
| `image24.png` | -23095934017900-18741673206400 |
| `image25.png` | On the Server Certificates page, you will see an existing self-sign certificate. This cert... |
| `image26.png` | At the Create Certificate page, refer to the following to fill out the properties. The mos... |
| `image27.png` | 020000Ensure this match with your Certificate Authority Name and with the correct ADCS S... |
| `image28.png` | Once you have pressed the Finish button. Your request should be automatically endorsed by ... |
| `image29.png` | Click Bindings. |
| `image30.png` | Click Bindings. |
| `image31.png` | 00Download and install CA certificate. |
| `image1.png` | 00Download and install CA certificate. |
| `image1.png` | (no caption - decorative or continuation) |
| `image32.png` | Search for your internet options and start. |
| `image33.png` | Internet Properties -&gt; Content -&gt; Certificates -&gt; Trusted Root Certification Auth... |
| `image34.png` | (no caption - decorative or continuation) |
| `image35.png` | https://&lt;FQNA your Root CA Server&gt;/certsrv |
| `image36.png` | Click on the “Download a CA certificate, certificate chain or CRL” link. (See below) |
| `image37.png` | Check that Current [&lt;Your Root CA Record&gt;] is selected and click Download CA certifi... |
| `image38.png` | No, do not open the file directly. |
| `image39.png` | No, do not open the file directly. |
| `image40.png` | No, do not open the file directly. |
| `image41.png` | Click the Next button to start the Certificate Import Wizard. When asked about Certificate... |
| `image1.png` | 020000Set up as an Issuing CA to issue IPSec certificates to other systems. |
| `image42.png` | Locate and add in ‘Certificate Templates’. Close the Add/Remove Snap-in screen. |
| `image43.png` | Click OK to add in the snap-in. Double-click Certificate Templates on the left side of the... |
| `image60.png` | For the current ST2612 Lab setup, we should select Server 2016 for both settings. |
| `image61.png` | For the current ST2612 Lab setup, we should select Server 2016 for both settings. |
| `image62.png` | For the current ST2612 Lab setup, we should select Server 2016 for both settings. |
| `image44.png` | For the current ST2612 Lab setup, we should select Server 2016 for both settings. |
| `image64.png` | For the current ST2612 Lab setup, we should select Server 2016 for both settings. |
| `image45.png` | On the Request Handling Tab, check Allow private key to be exported checkbox. (This is to ... |
| `image46.png` | At the left pane, click on the Certificate Templates to view all the current enabled templ... |
| `image47.png` | Right click on the Certification Template and choose New Certificate Template to Issue |
| `image48.png` | At the next screen, select SMW IPSec template (The one you have created it previously), an... |

## `smw_pract4_part2_Optional_Lab.docx`

| Image | Caption (preceding text) |
|---|---|
| `image1.png` | 020000Web pages transmitted securely using HTTPS protocol. |
| `image2.png` | 45640771497595440542545Request for SSL certificate |
| `image1.png` | 020000Request for SSL certificate |
| `image3.png` | Logon to Win 10 with any account, browse to https://&lt;FQDN of your Server1&gt; |
| `image4.png` | webdoc should be there if you have completed lab 4 correctly. |
| `image5.png` | Access to personal node, try to enroll for a new certificate: |
| `image6.png` | Click on the Show all template checkbox to investigate. |
| `image7.png` | On SMWCA, login as an Enterprise Admin group user (e.g., smw_srv2022), bring up the ADCS m... |
| `image8.png` | At the Certificate Templates Console, locate the Web Server entry from the list of all the... |
| `image9.png` | At the Web Server Properties menu, select the 'Security' Tab. You will see the current sec... |
| `image10.png` | You should update the security permission settings as shown below. That’s, add in the entr... |
| `image11.png` | Repeat Step ii to step iv. This time the list of the available certificates should include... |
| `image12.png` | At the General Tab, fill out meaningful Friendly name and Description regarding this new c... |
| `image13.png` | 29468075715At the Subject Tab, (It is highlighted with the sign) as this is the Ta... |
| `image14.png` | The &lt;Type&gt; part refers to the available choices in the corresponding dropdown list. ... |
| `image15.png` | Add in the Subject name Type/Value entries: |
| `image16.png` | Add one Type/Value entry to the Alternative name: |
| `image17.png` | Click Apply and OK button to commit the changes and return to the previous menu. Now you c... |
| `image18.png` | When you see the request result page, click Finish to close the menu. Close the MMC. That'... |
| `image19.png` | You can now proceed to 'bind' the newly created SSL cert to your Server1 web server. On Se... |
| `image20.png` | At the Site Bindings menu, you may add in the https binding. You need to select the SSL ce... |
| `image21.png` | To check. On Win 10, repeat step 1 of this exercise. Try to surf to https//&lt;the FQDN if... |
| `image22.png` | Expand your server, expand Sites, right click on Default Web Site, and create a new Virtua... |
| `image23.png` | &lt;/html&gt; |
| `image24.png` | 5590931906464001925511685583https |
| `image25.png` | (no caption - decorative or continuation) |
| `image26.png` | The next step is to enforce the MutualSSL site to only allow HTTPS access. Go to the conso... |
| `image27.png` | At the SSL Settings pane, check the Require SSL box. Then click the ‘Apply’ link at the Ac... |
| `image28.png` | Access to the MutualSSL site via HTTP protocol from your client image should be denied now... |
| `image29.png` | To tighten the security of the SSL Web Directory further, we can enable the ‘Require Clien... |
| `image30.png` | You may see a response like the screen shot shown below. If you do not see this error, try... |
| `image31.png` | 00click on the Authentication icon. |
| `image32.png` | 00 Only enable Windows Authentication and disable all the rest. |
| `image33.png` | Apply what you have from the previous exercise, login as mrg1 (Domain user) to your Win 10... |

## `smw_pract5_part1.docx`

| Image | Caption (preceding text) |
|---|---|
| `image1.png` | Start Group Policy Management Console. Right-click on Group Policy Objects and create a ne... |
| `image2.png` | (no caption - decorative or continuation) |
| `image3.png` | 020000The three default IPsec policies |
| `image4.png` | Right-click on 'IP Security Policies on Active Directory' and choose Create IP Security Po... |
| `image5.png` | Set the name of the new IP Security Policy to “ServerOneICMP”. |
| `image6.png` | On the Completing the IP Security Policy Wizard Page, verify that the edit properties box ... |
| `image7.png` | After the wizard is ended, the ServerOneICMP Properties setting window will be activated, ... |
| `image8.png` | 020000Ensure this entry is unchecked and click the Add button. |
| `image9.png` | Add a new IP Filter List with the name,'ServerOneICMP Traffic'. Click Add will bring up th... |
| `image10.png` | Mirrored: Yes (Check). |
| `image11.png` | Click 'Finish' to end the Wizard: |
| `image12.png` | In the next screen click 'OK' to close the ServerOneICMP Traffic Filter list and continue ... |
| `image13.png` | (no caption - decorative or continuation) |
| `image14.png` | Click Next to go to the Filter Action screen. |
| `image15.png` | In the Filter action screen (as shown in the above), there are three default Filter action... |
| `image16.png` | (no caption - decorative or continuation) |
| `image17.png` | [Select Negotiate Security for filter Action Behavior] |
| `image18.png` | [Do not allow unsecured communication] |
| `image19.png` | [For IP Traffic Security - use Custom settings – Click on the Settings button to bring up ... |
| `image20.png` | After going back to the IP Traffic Security setting screen, click 'Next' will bring to the... |
| `image21.png` | After going back to the IP Traffic Security setting screen, click 'Next' will bring to the... |
| `image22.png` | For Authentication Method, select (pre-shared key) and set the string value to “abc123def”... |
| `image23.png` | Click Next and you will complete with the Security Rule Wizard. |
| `image24.png` | Right click ServerOneICMP and choose Assign. |
| `image25.png` | 4000020000If Server1 is in the memberServerOU, then right-click on memberServerOU and choo... |
| `image26.png` | You will see find the ServerOneICMP IPsec policy already listed in the GPO. (But it is in ... |

## `smw_pract5_part2.docx`

| Image | Caption (preceding text) |
|---|---|
| `image1.png` | 192.168.186.86/24 (using Host-only VMNET) |
| `image2.png` | 192.168.186.86/24 (using Host-only VMNET) |
| `image3.png` | On Request Handling tab, click Allow private key to be exported. |
| `image4.png` | At Extension tab, select Application Policies and click Edit. |
| `image5.png` | Remove the default "IP security IKE intermediate" Application policies and add "Server Aut... |
| `image6.png` | (no caption - decorative or continuation) |
| `image7.png` | Edit the Key Usage Extension, ensure that Digital signature is selected. If it is, click C... |
| `image8.png` | In the security tab, ensure Domain Computers are included in the Group or usernames sectio... |
| `image9.png` | In General tab give template, a name, e.g., VPN. |
| `image10.png` | Finally, bring up the Certification Authority management console and issue the newly creat... |
| `image11.png` | (no caption - decorative or continuation) |
| `image12.png` | Login as domain administrator at the VPN server, bring up the MMC with Certificate (Comput... |
| `image13.png` | At the console, right click Personal and select All Tasks to Request New Certificate …. |
| `image14.png` | At the console, right click Personal and select All Tasks to Request New Certificate …. |
| `image15.png` | At the Certificate Enrollment page, select the VPN Enrollment Policy entry. |
| `image16.png` | Click the Details column to reveal the Properties button. |
| `image17.png` | Click on the Properties button to modify some of the properties: |
| `image18.png` | (no caption - decorative or continuation) |
| `image19.png` | At the subject tab, add in the Common name and Alternative name properties your vpn server... |
| `image20.png` | Continue from the previous step. You will see the newly enrolled VPN certificate on the ma... |
| `image21.png` | You need to select the option of exporting the certificate with its private key, to protec... |
| `image22.png` | See setting below on the Export File Format page. |
| `image23.png` | Provide a 'strong' password in the Security page. |
| `image24.png` | Finally, save the exported certificate to a specific file. |
| `image25.png` | Now you can copy the file to the client workstation, login as administrative account and r... |
| `image26.png` | At Client's MMC with certificate snap-in: |
| `image27.png` | On VPN server, add Network Policy Server and Remote Access roles. |
| `image28.png` | At select role services – check the 'DirectAccess and VPN(RA)' and 'Routing'. |
| `image29.png` | You will be prompted to complete the deployment of the new roles. |
| `image30.png` | In our case, select the Deploy VPN Only option. |
| `image31.png` | The Wizard will bring up the Routing and Remote Access console; you can right click the VP... |
| `image32.png` | Choose Remote access (dial up or VPN) configuration. |
| `image33.png` | Opt for ‘VPN’ access. |
| `image34.png` | Select the interface that faces the simulated internet side. |
| `image35.png` | The next page is to prompt for using existing DHCPD or using static range of IP assignment... |
| `image36.png` | Select ‘No’ on the following page: |
| `image37.png` | At the IPV4 tab, ensure the Adapter for the name resolution is selected correctly, i.e. Th... |
| `image38.png` | In my case, it is Ethernet 0: |
| `image39.png` | At the routing and remote access console, right click at Remote Access Logging and Polices... |
| `image40.png` | On the Network Policy Server console, click on Network Policies. You can see the two defau... |
| `image41.png` | We need to configure and enable the first policy, "Connection to Microsoft ……". Right clic... |
| `image42.png` | At Overview tab, select Grant Access, ignore user account dial in properties and set the s... |
| `image43.png` | At condition tab, add in the User Groups condition to allow all Domain User to connect. |
| `image44.png` | At constraint tab, select the authentication setting based on the following: |
| `image45.png` | Click Apply and OK will bring you back to the main page: |
| `image46.png` | Client must be in the subnet and assign with IP address where the VPN server is externally... |
| `image47.png` | At the Client PC, start a new session of notepad.exe (run as administrator), open the host... |
| `image48.png` | Add in the required entry: |
| `image49.png` | Login as the administrator at the client PC, bring up the Network and Sharing Center, sele... |
| `image50.png` | Choose 'Connect to a workplace' and click the 'Next' button. |
| `image51.png` | In the next page, choose 'Use my Internet connection (VPN) |
| `image52.png` | Choose 'I'll set up an Internet connection later' |
| `image53.png` | In the final page, specify the correct vpn domain name, destination name (for display) and... |
| `image54.png` | The vpn connection should be created, and you will be prompted: |
| `image55.png` | To ensure the client 'only' uses the IKEv2 protocol, you need to update the 'properties' o... |
| `image56.png` | At the Security tab, specify the VPN type to IKEv2, and the Authentication Protocol based ... |
| `image57.png` | At the Network connection panel, right click at the swm VPN connection and select Connect/... |
| `image58.png` | It will bring up the Network connection menu, click on the smw VPN Connection to display t... |
| `image59.png` | At the sign in panel, you can sign in with any valid domain user account: |
| `image60.png` | If the connection is successful, you will see the following: |
| `image61.png` | That's it, you may now try to see if you are in the Domain network (i.e., check your ip ad... |
| `image62.png` | While your client is connected to the VPN server, you can check for its status on the remo... |

## `ST2612_Tutorial4_2627.docx`

| Image | Caption (preceding text) |
|---|---|
| `image1.png` | Each certificate should contain a URL to the issuer's CRL and/or OCSP responder. |
| `image2.png` | Each certificate should contain a URL to the issuer's CRL and/or OCSP responder. |

## `ST2612_Tutorial5_2627.docx`

| Image | Caption (preceding text) |
|---|---|
| `image1.png` | What is your view of Lecture 5 slides 9 ? The question of whether the IPsec applied in tha... |


