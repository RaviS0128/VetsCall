# Vets Call — Complete User & Administrator Manual

> Target Stack: ASP.NET WebForms (.NET Framework 4.8) · C# · MS SQL Server (`VetsCallDB`)
> Solution: `VetsCall.Solution.sln` (22 Modules · 104 Tables · 46 Stored Procedures)

---

## 01. Software Setup & Installation (Visual Studio + MS SQL)
*ZIP extract karne se lekar pehle Login tak ka complete step-by-step setup guide.*

**Related Files:** `VetsCall.Solution.sln` · `Web.config` · `Login.aspx` · `01–09 SQL Scripts`

![Vets Call 4-step setup architecture diagram](/src/assets/images/manual_setup_architecture_1797834264451.jpg)
*Figure 1: Vets Call 4-Step Deployment Flow — SQL Server → Visual Studio (.sln) → Web.config → Browser / IIS*

### Step 01.1: ZIP Extract karein aur SQL Database banayein
VetsCall_WebForms_MSSQL_Project.zip ko extract karein. SSMS (SQL Server Management Studio) kholein aur VetsCall.Database folder ki 01 se 09 tak scripts sequence mein execute karein (ya seedha ALL_IN_ONE_VetsCallDB.sql run karein). Isse 104 tables aur 46 Stored Procedures ban jayenge.
> Page/File: `VetsCall.Database/ALL_IN_ONE_VetsCallDB.sql`

### Step 01.2: Visual Studio mein Solution Open karein
Visual Studio 2019 ya 2022 mein root folder ki VetsCall.Solution.sln double-click karke kholein. Solution Explorer mein VetsCall.DAL, VetsCall.BAL, VetsCall.Web aur VetsCall.Database folder auto-loaded milenge.
> Page/File: `VetsCall.Solution.sln`

### Step 01.3: Web.config Connection String update karein
VetsCall.Web/Web.config mein connectionStrings section mein apne MS SQL Server ka Data Source (e.g., localhost\SQLEXPRESS), Initial Catalog=VetsCallDB, aur SQL credentials set karein.
> Page/File: `VetsCall.Web/Web.config`

### Step 01.4: Build aur Run karein (F5)
VetsCall.Web project par right-click karke "Set as Startup Project" select karein. Build → Rebuild Solution (Ctrl+Shift+B) chalayein aur F5 press karein. Browser mein Unified Login screen khul jayegi.
> Page/File: `VetsCall.Web/Login.aspx`

### Step 01.5: Clinic Group, Branches aur Super Admin Setup
Pehle login ke baad Clinic Parameters (GSTIN, Drug License, Invoice Prefix, EMR 72-hr lock) aur Staff/Multi-Clinic Access mapping set karein taaki har doctor sirf apne assigned clinic ka data dekhe.
> Page/File: `Pages/Admin/ClinicParameters.aspx`

| Component | Requirement | Notes |
| --- | --- | --- |
| .NET Framework | v4.8 Developer Pack | Visual Studio 2019/2022 with ASP.NET workload |
| Database | MS SQL Server 2019 / 2022 | Express edition testing ke liye sufficient hai |
| Hosting | IIS Express (Dev) / IIS 10 (Live) | HTTPS SSL certificate recommend kiya jata hai |

**Pro Tip:** Live server par jaane se pehle Web.config mein customErrors="RemoteOnly" aur debug="false" zaroor set karein.

---

## 02. Dashboard, 4-Row Pinned Banner & Message Board
*Clinic ka daily control center — staff alerts, client portal messages aur active patient banner.*

**Related Files:** `ClientPatientDashboard.aspx` · `MessageBoard.aspx` · `CallMemoModal.ascx`

![Vets Call Dashboard overview with pinned 4-row banner and 12-month revenue chart](/src/assets/images/manual_dashboard_overview_1797834227836.jpg)
*Figure 2: Vets Call Main Workspace — Left Navigation, Pinned Owner/Pet/Balance Banner, Daily KPIs aur 12-Month Revenue Chart*

### Step 02.1: Top Bar Global Search & Active Clinic Switcher
Top bar se staff apna active clinic branch switch kar sakta hai (multi-location clinics ke liye). Search box mein naam, phone, microchip, ya case number likh kar kisi bhi client/patient ko turant dhoondein.
> Page/File: `Pages/Clients/GlobalSearch.aspx`

### Step 02.2: 4-Row Pinned Client / Patient Banner samjhein
Ek baar kisi client/pet ko select karne ke baad woh har screen ke upar pinned rehta hai: Row 1 mein Owner contact & balance, Row 2 mein Pet details & Referral Dr, Row 3 mein EMR View links, aur Row 4 mein Add EMR quick actions milte hain.
> Page/File: `Controls/ClientHeaderRow.ascx`

### Step 02.3: Daily Message Board & Client Call Memos
Morning shift mein Message Board kholein: My Messages (private tasks), Public Messages (clinic-wide announcements) aur Client Portal Messages right side mein dikhte hain. Kisi bhi phone call ko Call Memo mein save karein taaki woh directly EMR aur assigned doctor ke alert mein aa jaye.
> Page/File: `Pages/Comm/MessageBoard.aspx`

**Pro Tip:** Agar screen par zyada space chahiye (jaise Plan Builder ya Flow Sheet par), to top right "Hide 4-Row Banner" button click karke rows 3–4 collapse kar sakte hain.

---

## 03. Client & Patient Registration (With GSTIN & Age Y/M/W)
*Pet owner aur uske multiple pets ko register karne aur purane paper case numbers migrate karne ka process.*

**Related Files:** `ClientRegister.aspx` · `PatientRegister.aspx` · `QuickRegister.aspx` · `GlobalSearch.aspx`

### Step 03.1: New Client Add karein
Clinic/Referring Clinic, Title, First/Last Name, Other Language Name, Primary Phone, Address, City/State, Guardian/Spouse detail aur Client GSTIN (B2B tax invoice par print hone ke liye) fill karein.
> Page/File: `Pages/Clients/ClientRegister.aspx`

### Step 03.2: Email Options (Client Portal Access)
Valid Email enter karne par Client Portal welcome mail auto-queue hota hai. Agar client email na de, to "Client declines to give email" ya "Generate Internal Email" checkbox tick karein.
> Page/File: `Pages/Clients/ClientRegister.aspx`

### Step 03.3: Multiple Patients & Linked Dropdowns
Ek owner ke unlimited pets add kar sakte hain. Species select karte hi Breed aur Color dropdown auto-filter hote hain. Purane clinic registers migrate karne ke liye Case Numbers comma (,) se separate karke enter karein. Age ya to Birth Date se ya Years/Months/Weeks mein bharein aur weight unit (KG/G/LB/OZ) select karein.
> Page/File: `Pages/Clients/PatientRegister.aspx`

### Step 03.4: Walk-In ke liye Quick Register use karein
Busy reception hours mein sirf basic fields ke sath QuickRegister.aspx se Client + Patient ek hi screen mein save karein — system auto-redirect karke Scheduler khol dega.
> Page/File: `Pages/Clients/QuickRegister.aspx`

**Pro Tip:** Naya patient save hote hi MS SQL procedure usp_AssignDefaultMedicalRecord apne aap "Common Patient Medical Record" folder create kar deta hai.

---

## 04. Appointments, Staff Rota & Waiting List TV
*10-minute color-coded schedule, multi-clinic doctor shifts aur lobby TV token display.*

**Related Files:** `AppointmentView.aspx` · `Scheduler.aspx` · `RotaSchedule.aspx` · `WaitingList.aspx` · `WaitingListTV.aspx`

### Step 04.1: Appointment Book karein (Conflict Check ke sath)
Scheduler mein Doctor, Date/Time, Duration (10/15/20/30 min) aur Reason select karein. System usp_CheckSlotAvailability se batata hai ki doctor free hai ya busy. SMS/Email confirmation queue ho jata hai.
> Page/File: `Pages/Appointments/Scheduler.aspx`

### Step 04.2: Status Workflow Advance karein
Appointment View ya Waiting List par status badge click karke live cycle chalayein: BOOKED → CHECKIN → WAITING → ATTENDING → COMPLETED. Reception ko live waiting time (minutes) dikhta rehta hai.
> Page/File: `Pages/Appointments/AppointmentView.aspx`

### Step 04.3: Cart-Ready Signal (Red → Green)
Treatment complete hone par Doctor Waiting List par red Cart icon click karke green kar deta hai — reception ko turant signal mil jata hai ki patient checkout aur payment ke liye ready hai.
> Page/File: `Pages/Appointments/WaitingList.aspx`

### Step 04.4: Waiting Room Lobby TV Board
WaitingListTV.aspx URL ko reception ke TV browser mein full-screen (F11) khol dein. Ye page har 30 second mein auto-refresh hota hai aur WaitingListHandler.ashx JSON feed se live queue dikhata hai.
> Page/File: `Pages/Appointments/WaitingListTV.aspx`

| Status | Meaning | Action By |
| --- | --- | --- |
| CHECKIN | Owner clinic pahunch chuka hai | Receptionist |
| WAITING | Lobby mein apni turn ka wait kar raha hai | Receptionist / Nurse |
| ATTENDING | Doctor room ke andar checkup chal raha hai | Doctor |
| COMPLETED | Consultation done, checkout/IPD ready | Doctor / Cashier |

---

## 05. EMR (POMR), SOAP Notes, Consent & Exam Visual Charts
*Problem-oriented medical folders, 72-hour legal locking, digital signatures aur Eye/Body/Dental marking.*

**Related Files:** `MedicalRecordTimeline.aspx` · `MedicalRecordFolder.aspx` · `SoapEditor.aspx` · `ExamCharts.aspx` · `ConsentSignature.aspx`

![Vets Call EMR POMR timeline and Eye, Body, Dental visual annotation charts](/src/assets/images/manual_emr_charts_1797834231200.jpg)
*Figure 3: Vets Call EMR Screen — Problem List, Vaccine Reminders, Circular Timeline Badges (PLA/DIA/EXA/MSG) & Eye/Body/Dental Charts*

### Step 05.1: POMR Folders aur Timeline Badges
Har bimari/ailment ka alag folder rakhein (e.g., Skin Issue, Fever, Common Record). Timeline mein latest entry sabse upar dikhti hai color-coded badges ke sath: COM (Complaint), HIS (History), EXA (Exam), DIA (Diagnostic), PLA (Plan), MSG (Memo), ASM (Assessment), ANA (Anesthesia), OPE (Operative).
> Page/File: `Pages/EMR/MedicalRecordTimeline.aspx`

### Step 05.2: SOAP Notes & 72-Hour Medico-Legal Lock
SoapEditor.aspx mein Subjective, Objective, Assessment aur Plan record karein. System har entry par Author (staff) aur Clinician (doctor) stamp karta hai. Configured hours (default 72h) ke baad record auto-lock ho jata hai taaki medico-legal tampering na ho.
> Page/File: `Pages/EMR/SoapEditor.aspx`

### Step 05.3: Eye, Body aur Dental Chart Annotation
ExamCharts.aspx kholein, Eye / Body / Dental tab select karein, pen color chunein (Red/Blue/Black) aur mouse ya touch screen se lesion/fracture/dental issue draw karein. Notes likhkar "Save to EMR" dabate hi PNG snapshot timeline mein attach ho jata hai.
> Page/File: `Pages/EMR/ExamCharts.aspx`

### Step 05.4: Paperless Digital Consent & Lab Queue
Surgery ya Anesthesia se pehle ConsentSignature.aspx par tablet/mouse se owner ka signature capture karein. IDEXX/Antech/Fuji lab equipment reports UploaderApi.ashx ke through Pending Labs Queue mein aate hain — senior vet Review karke Approve & Post karega.
> Page/File: `Pages/Labs/PendingLabsQueue.aspx`

**Pro Tip:** Prescription labels print karne ke liye PrintRxLabel.aspx use karein — bottle par paste karne layak small/large Rx stickers ready format mein nikalte hain.

---

## 06. Treatment Plan Builder, GST Auto-Split Billing & OTC POS
*(Qty × Unit Rs.) + Fee Rs. formula, India GST Services (SAC) + Goods (HSN) auto-split aur Credits.*

**Related Files:** `PlanBuilder.aspx` · `OpenInvoicesPayments.aspx` · `InvoiceCheckout.aspx` · `PrintGstInvoice.aspx` · `OtcPos.aspx`

![Vets Call GST auto-split billing diagram splitting plan into SAC services invoice and HSN goods invoice](/src/assets/images/manual_gst_billing_1797834232454.jpg)
*Figure 4: Auto-Split GST Engine — Ek Treatment Plan se 2 alag invoices banti hain: Services Invoice (SAC) aur Pharmacy Goods Invoice (HSN + FIFO Batch)*

### Step 06.1: Treatment Plan banayein
PlanBuilder.aspx mein medicines, vaccines, lab tests, consultation aur packages add karein. Line total hamesha (Qty × Unit Rs.) + Fee Rs. formula se calculate hota hai. Drug items par Formulary (ADP) automatic mg/kg dosage suggest karta hai.
> Page/File: `Pages/Billing/PlanBuilder.aspx`

### Step 06.2: Active Plan → Cart / Estimate / Perform & Invoice
Agar client sochna chahta hai to Estimate save karein. Admitted IPD patients ke liye "Put in Cart" use karein. Final billing par "Generate Split GST Invoices" click karte hi system 2 alag sequential invoices bana deta hai — SRV (Services SAC) aur GDS (Goods HSN MRP reverse-tax).
> Page/File: `Pages/Billing/PrintGstInvoice.aspx`

### Step 06.3: Payment Collection & 7-Category Credits
OpenInvoicesPayments.aspx par client ka advance, excess payment, return goods, coupon ya adjustment credit dikhta hai. Multi-tender checkout se Cash + UPI + Card + Membership Card ek hi invoice par adjust kar sakte hain.
> Page/File: `Pages/Billing/OpenInvoicesPayments.aspx`

### Step 06.4: Walk-In OTC Sales & Shift Reconciliation
Pet shop ya pharmacy ke direct walk-in customers ke liye OtcPos.aspx use karein — FIFO sabse purana unexpired batch auto-pick hota hai. Shift end par DepositReconciliation.aspx se Cash/Card/UPI handover aur bank deposit tally karein.
> Page/File: `Pages/Billing/OtcPos.aspx`

**Pro Tip:** Inter-state billing mein Clinic StateCode ≠ Client StateCode hone par IGST automatically calculate hota hai; same state mein 50/50 CGST + SGST lagta hai.

---

## 07. Inventory, FIFO Batches, PO/GRN & Central Warehouse
*Batch expiry tracking, automatic buy list, vendor POs aur multi-clinic stock transfers.*

**Related Files:** `StockMaster.aspx` · `AutoPurchaseList.aspx` · `PurchaseOrders.aspx` · `GrnReceiving.aspx` · `CwDispatchQueue.aspx`

### Step 07.1: Auto Purchase / Buy List check karein
Jab bhi kisi medicine/item ki on-hand quantity uske Threshold Qty se neeche jaati hai, woh item automatically AutoPurchaseList.aspx mein aa jata hai. Yahan se seedha Vendor PO raise karein.
> Page/File: `Pages/Inventory/AutoPurchaseList.aspx`

### Step 07.2: GRN (Goods Receipt Note) Batch Receiving
Stock aane par GrnReceiving.aspx mein Batch/Lot No, Expiry Date, Received Qty, Free Qty, Purchase Cost aur MRP enter karein. Ek PO ke against partial multiple GRNs ban sakte hain.
> Page/File: `Pages/Inventory/GrnReceiving.aspx`

### Step 07.3: Expiry, Shrink & Controlled Drug Audit
KPI Dashboard ke "Stock at Near Expiry (Next 1 Month)" table ko weekly check karein. Damaged/expired stock ShrinkAndExpiry.aspx mein reason ke sath deduct karein. Narcotic/Schedule-X drugs ka record ControlledDrugLog.aspx mein maintain hota hai.
> Page/File: `Pages/Inventory/ControlledDrugLog.aspx`

### Step 07.4: Central Warehouse (CW) & Clinic-to-Clinic Transfer
Multi-location hospitals mein branch clinics CW ko PO bhejti hain; CW staff CwDispatchQueue.aspx se Courier AWB ke sath dispatch karta hai. Do branches ke beech stock shift karne ke liye TransferRequests.aspx (TR) aur TransferOrders.aspx (TO) use karein.
> Page/File: `Pages/Warehouse/CwDispatchQueue.aspx`

**Pro Tip:** FIFO (First-In First-Out) rule ensure karta hai ki nearest expiry batch sabse pehle sell ho, jisse expiry wastage kam se kam hota hai.

---

## 08. IPD Admissions, Whiteboard TV & 30-Min Flow Sheet
*Cage allotment, 120-day occupancy map aur Yellow (Due) → Green (Completed & Auto-Cart) nursing sheet.*

**Related Files:** `CageMap.aspx` · `AdmissionForm.aspx` · `Whiteboard.aspx` · `InPatientForm.aspx` · `ElectronicWhiteboardTV.aspx`

![Vets Call IPD cage whiteboard cards and 30-minute Yellow-to-Green nursing flow sheet](/src/assets/images/manual_ipd_workflow_1797834232451.jpg)
*Figure 5: IPD Ward Care — Top: Live Cage Cards (Red Pending / Green Done) · Bottom: 30-Min Flow Sheet (Yellow Due → Green Completed)*

### Step 08.1: Cage Availability check aur Admission
CageMap.aspx par Building/Floor/Ward aur 120-day occupancy dekhein. Free cage select karke AdmissionForm.aspx mein expected discharge date aur advance deposit save karein.
> Page/File: `Pages/Admissions/AdmissionForm.aspx`

### Step 08.2: 30-Minute Electronic Flow Sheet use karein
InPatientForm.aspx par nurse ko har patient ke Activity (Bath/BP/Temp/Walk), Nursing (Feeding), Prescriptions (Amox/Injection) aur Procedures excel grid mein dikhte hain. Scheduled box Yellow hota hai — kaam/dose complete hote hi click karein to woh Green (✓) ho jata hai aur medicine fee auto-cart ho jati hai.
> Page/File: `Pages/Admissions/InPatientForm.aspx`

### Step 08.3: Ward Electronic Whiteboard TV
ICU ya Ward ke TV par ElectronicWhiteboardTV.aspx khol kar rakhein. Isse doctors/nurses ko door se dikh jata hai kis cage ka kaunsa medicine/diagnostic pending (Red) hai aur kaunsa complete (Green).
> Page/File: `Pages/Admissions/ElectronicWhiteboardTV.aspx`

**Pro Tip:** Discharge ke waqt cart mein jama saari daily medicines + cage stay charges ka ek consolidated final GST invoice banayein.

---

## 09. Membership Cards, Vaccines, Referrals & Client Portal
*Prepaid Gold/Silver/Platinum cards, auto-booster reminders, referring doctors aur pet-owner login.*

**Related Files:** `MembershipCards.aspx` · `ReminderTracker.aspx` · `ReferralHospital.aspx` · `Portal/MyPets.aspx`

### Step 09.1: Membership Cards & Coupons
Client ko Gold, Silver, Platinum ya Charity card assign karein. Top-up amount advance ledger mein store hota hai aur checkout par direct redeem ya discount apply kar sakte hain. Header ke Membership button se popover balance turant check karein.
> Page/File: `Pages/Billing/MembershipCards.aspx`

### Step 09.2: Self-Reminding Vaccine Boosters
Jab bhi vaccine invoice hota hai, VaccineRules ke hisaab se next booster reminder (DUE date) auto-create ho jata hai. Reception ReminderTracker.aspx se due list nikal kar Email/SMS/WhatsApp follow-up call log kar sakta hai.
> Page/File: `Pages/Compliance/ReminderTracker.aspx`

### Step 09.3: Referral Hospitals & Email / XML EMR Share
Outside doctor se refer hue patients par ReferralHospital.aspx se EMR summary seedha Owner, Referring Doctor aur Referring Clinic ko ek click mein Email / PDF / XML bhejein.
> Page/File: `Pages/Referrals/ReferralHospital.aspx`

### Step 09.4: Pet Owner Client Portal
Clients same Login.aspx se login karke apne pets (MyPets.aspx), vaccine certificates, past invoices (MyInvoices.aspx), pre-visit symptoms (PreVisitHistory.aspx) aur online appointment requests (BookAppointment.aspx) manage kar sakte hain.
> Page/File: `Portal/MyPets.aspx`

---

## 10. Roles (700+ Permissions), BI Reports & Troubleshooting
*Menu access control, 100+ Financial/Audit reports aur common SQL/IIS errors ke solutions.*

**Related Files:** `ConfigureRoles.aspx` · `ExecutiveDashboard.aspx` · `ReportCatalog.aspx` · `GstrExport.aspx`

### Step 10.1: Role-Based Access Control (RBAC)
ConfigureRoles.aspx mein har role (Admin, Doctor, OPD, Practice Manager, Receptionist, Client) ke liye View/Add/Edit/Delete/Approve rights granularly toggle karein. Doctors/Receptionists ko financial reports se hide rakha ja sakta hai.
> Page/File: `Pages/Admin/ConfigureRoles.aspx`

### Step 10.2: Executive KPI Dashboard & 100+ Reports
ExecutiveDashboard.aspx mein New Clients, Patient Visits, Surgeries, Vaccines Due, 12-month Revenue graph aur Near-Expiry Stock milta hai. ReportCatalog.aspx se Financial Snapshot, AR Ageing (0–30/31–60/61–90/90+) aur GSTR-1 export run karein.
> Page/File: `Pages/Dashboard/ExecutiveDashboard.aspx`

### Step 10.3: Daily Backup & Audit Routine
MS SQL Server Agent se VetsCallDB ka daily night full backup schedule karein. AuditLogs table har critical action (delete, discount, message post) ko user aur timestamp ke sath save karta hai.
> Page/File: `VetsCall.Database/01_Master_Config_RBAC.sql`

| Common Issue | Probable Cause | Quick Fix |
| --- | --- | --- |
| Login failed / SQL timeout | Wrong connection string or SQL service stopped | Check Web.config Server Name & SQL Server (SQLEXPRESS) service status |
| Permission Denied redirect | Role ko Page MenuKey assigned nahi hai | Admin login se ConfigureRoles.aspx mein CanView checkbox enable karein |
| Insufficient FIFO stock error | Batch expired ya on-hand qty zero hai | GrnReceiving.aspx se naya batch/expiry receive karein |

**Pro Tip:** Kisi bhi naye staff ko train karne ke liye ClinicalWorkflowWizard.aspx ("How-To" guided steps) sabse aasaan tool hai.

---
