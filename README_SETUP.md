# Vets Call — Complete ASP.NET WebForms (.NET 4.8) + C# + MS SQL Project

## 1. Run MS SQL Database Scripts (SSMS)
Run all 7 files inside `VetsCall.Database/` in order (or execute `ALL_IN_ONE_VetsCallDB.sql`):
1. 01_Master_Config_RBAC.sql
2. 02_Client_Patient_EMR_SOAP.sql
3. 03_Appointments_Rota_WaitingList.sql
4. 04_Billing_GST_PlanBuilder_Payments.sql
5. 05_Inventory_CW_FIFO_IPD.sql
6. 06_StoredProcedures_GST_FIFO.sql
7. 07_Referrals_Charts_Membership_Flow.sql

## 2. Create Visual Studio 2022 Solution
- Blank Solution: `VetsCall.Solution`
- Class Libraries (.NET Framework 4.8): `VetsCall.DAL`, `VetsCall.BAL`
- ASP.NET Web Application (.NET Framework -> Web Forms): `VetsCall.Web`
- Copy all generated `.aspx`, `.aspx.cs`, `Site.Master`, `Site.Master.cs`, `Content/vetscall.css`, and `Web.config` files.
- Update `Data Source=.` in `Web.config` to your SQL Server instance name (e.g. `.\SQLEXPRESS`).

## 3. 1:1 Preview-to-Code Screen Parity
Every single preview screen maps directly to its complete `.aspx` + `.aspx.cs` code-behind:
- Message Board -> `Pages/Home/MessageBoard.aspx` + `.cs`
- Add Client -> `Pages/Clients/ClientRegister.aspx` + `.cs`
- Add Patient -> `Pages/Clients/PatientRegister.aspx` + `.cs`
- EMR Timeline -> `Pages/EMR/MedicalRecordTimeline.aspx` + `.cs`
- Eye/Body/Dental Charts -> `Pages/EMR/ExamCharts.aspx` + `.cs`
- Plan Builder (GST Split) -> `Pages/Billing/PlanBuilder.aspx` + `.cs`
- Open Invoices & Credits -> `Pages/Billing/OpenInvoicesPayments.aspx` + `.cs`
- Appointments -> `Pages/Appointments/AppointmentView.aspx` + `.cs`
- IPD Whiteboard -> `Pages/Admissions/Whiteboard.aspx` + `.cs`
- In-Patient Form (30-min) -> `Pages/Admissions/InPatientForm.aspx` + `.cs`
- Referral Hospital -> `Pages/Referrals/ReferralHospital.aspx` + `.cs`
- Configure Roles -> `Pages/Admin/ConfigureRoles.aspx` + `.cs`
- KPI Dashboard -> `Pages/Dashboard/ExecutiveDashboard.aspx` + `.cs`