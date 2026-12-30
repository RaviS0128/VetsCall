<%@ Page Title="SaaS Platform Admin Console" Language="C#" AutoEventWireup="true"
    CodeBehind="SuperAdminConsole.aspx.cs" Inherits="VetsCall.Web.Pages.SaaS.SuperAdminConsole" %>
<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <meta charset="utf-8" />
    <title>Vets Call — SaaS Platform Admin Console</title>
    <link href="~/Content/vetscall.css" rel="stylesheet" />
</head>
<body style="background:#f1f5f9;">
<form id="form1" runat="server" enctype="multipart/form-data">
    <header style="background:#0f172a;color:#fff;padding:12px 24px;display:flex;justify-content:space-between;align-items:center;" class="no-print">
        <div>
            <strong style="font-size:16px;">Vets Call SaaS Admin Console</strong>
            <span style="margin-left:10px;font-size:12px;color:#cbd5e1;">Separate Platform Administration — Clinics &amp; 14-Day Trials</span>
        </div>
        <div style="display:flex;align-items:center;gap:14px;font-size:12px;">
            <span>Signed in: <strong><asp:Literal ID="litAdminName" runat="server" /></strong></span>
            <a href="/Login.aspx" style="color:#c4b5fd;text-decoration:none;">Clinic Login</a>
            <asp:LinkButton ID="lnkSignOut" runat="server" Text="Sign Out" OnClick="lnkSignOut_Click" style="color:#fca5a5;text-decoration:none;font-weight:600;" />
        </div>
    </header>

    <main style="max-width:1380px;margin:0 auto;padding:20px;">
        <asp:Literal ID="litStatus" runat="server" />

        <div class="vc-kpi-grid no-print">
            <div class="vc-kpi-box"><div style="font-size:12px;color:#64748b;">Total Registered Clinics</div><div class="vc-kpi-val"><asp:Literal ID="litKpiTotal" runat="server" Text="0" /></div></div>
            <div class="vc-kpi-box"><div style="font-size:12px;color:#64748b;">Active Paid Clinics</div><div class="vc-kpi-val" style="color:#15803d;"><asp:Literal ID="litKpiActive" runat="server" Text="0" /></div></div>
            <div class="vc-kpi-box"><div style="font-size:12px;color:#64748b;">Active 14-Day Trials</div><div class="vc-kpi-val" style="color:#5b21b6;"><asp:Literal ID="litKpiTrials" runat="server" Text="0" /></div></div>
            <div class="vc-kpi-box"><div style="font-size:12px;color:#64748b;">Expiring Within 7 Days</div><div class="vc-kpi-val" style="color:#b45309;"><asp:Literal ID="litKpiExpiring" runat="server" Text="0" /></div></div>
            <div class="vc-kpi-box"><div style="font-size:12px;color:#64748b;">Suspended / Expired</div><div class="vc-kpi-val" style="color:#b91c1c;"><asp:Literal ID="litKpiBlocked" runat="server" Text="0" /></div></div>
        </div>

        <asp:Panel ID="pnlCredCard" runat="server" Visible="false" style="background:#f5f3ff;border:2px solid #7c3aed;border-radius:12px;padding:18px;margin-bottom:16px;">
            <div style="display:flex;justify-content:space-between;align-items:center;gap:16px;flex-wrap:wrap;">
                <div>
                    <h3 style="margin:0 0 6px;color:#4c1d95;">Issued Clinic Login Credentials (Share With Hospital Owner)</h3>
                    <div style="font-size:13px;line-height:1.8;">
                        <strong>Clinic Name:</strong> <asp:Literal ID="litCredClinic" runat="server" /><br />
                        <strong>Unique Clinic Code:</strong> <span class="font-mono" style="font-size:15px;font-weight:700;color:#4c1d95;"><asp:Literal ID="litCredCode" runat="server" /></span><br />
                        <strong>Login URL:</strong> <span class="font-mono">/Login.aspx</span><br />
                        <strong>Username:</strong> <span class="font-mono"><asp:Literal ID="litCredUser" runat="server" /></span><br />
                        <strong>Password (One-Time Display):</strong> <span class="font-mono" style="font-weight:700;"><asp:Literal ID="litCredPass" runat="server" /></span><br />
                        <strong>Valid Until:</strong> <asp:Literal ID="litCredExpiry" runat="server" />
                    </div>
                    <button type="button" onclick="window.print()" class="btn-secondary no-print" style="margin-top:10px;">Print / Save Credential Slip</button>
                </div>
                <asp:Image ID="imgCredLogo" runat="server" Visible="false" style="max-height:80px;max-width:150px;object-fit:contain;border:1px solid #cbd5e1;border-radius:8px;background:#fff;padding:6px;" />
            </div>
        </asp:Panel>

        <div class="vc-card no-print">
            <h2>1. Register New Hospital / Clinic (Auto-Generate Unique Code, User ID &amp; Password)</h2>
            <div class="vc-subtitle">Enter all hospital details once — logo, address, GSTIN, user limit &amp; validity. Both Admin entries and 14-day self-trial entries are stored in the same <code>dbo.Tenants</code> table with isolated clinic data.</div>
            <div class="vc-form-grid">
                <div class="vc-field vc-col-2"><label>Hospital / Group Name *</label><asp:TextBox ID="txtNewName" runat="server" CssClass="vc-input" placeholder="e.g. PawCare Super Specialty Hospital" /></div>
                <div class="vc-field"><label>Owner / Contact Person *</label><asp:TextBox ID="txtNewOwner" runat="server" CssClass="vc-input" /></div>
                <div class="vc-field"><label>Contact Phone *</label><asp:TextBox ID="txtNewPhone" runat="server" CssClass="vc-input" /></div>
                <div class="vc-field"><label>Owner / Official Email *</label><asp:TextBox ID="txtNewEmail" runat="server" CssClass="vc-input" /></div>
                <div class="vc-field"><label>Website (Optional)</label><asp:TextBox ID="txtNewWebsite" runat="server" CssClass="vc-input" /></div>
                <div class="vc-field vc-col-2"><label>Hospital Logo (PNG/JPG/WEBP, max 2 MB)</label><asp:FileUpload ID="fuNewLogo" runat="server" CssClass="vc-input" /></div>
                <div class="vc-field vc-col-2"><label>Full Address</label><asp:TextBox ID="txtNewAddress" runat="server" CssClass="vc-input" /></div>
                <div class="vc-field"><label>City</label><asp:TextBox ID="txtNewCity" runat="server" CssClass="vc-input" /></div>
                <div class="vc-field"><label>State Name</label><asp:TextBox ID="txtNewStateName" runat="server" CssClass="vc-input" Text="Maharashtra" /></div>
                <div class="vc-field"><label>GST State Code</label><asp:TextBox ID="txtNewStateCode" runat="server" CssClass="vc-input" Text="27" /></div>
                <div class="vc-field"><label>Pincode</label><asp:TextBox ID="txtNewZip" runat="server" CssClass="vc-input" /></div>
                <div class="vc-field"><label>GST No (GSTIN)</label><asp:TextBox ID="txtNewGstin" runat="server" CssClass="vc-input" /></div>
                <div class="vc-field"><label>Drug License No</label><asp:TextBox ID="txtNewDrugLic" runat="server" CssClass="vc-input" /></div>
                <div class="vc-field"><label>SaaS Plan *</label><asp:DropDownList ID="ddlNewPlan" runat="server" CssClass="vc-select" /></div>
                <div class="vc-field"><label>No. of Users (Max Users Override)</label><asp:TextBox ID="txtNewMaxUsers" runat="server" CssClass="vc-input" placeholder="e.g. 15 (blank = plan default)" /></div>
                <div class="vc-field"><label>No. of Branches (Max Clinics)</label><asp:TextBox ID="txtNewMaxClinics" runat="server" CssClass="vc-input" placeholder="e.g. 3 (blank = plan default)" /></div>
                <div class="vc-field"><label>Validity Days *</label><asp:TextBox ID="txtNewValidityDays" runat="server" CssClass="vc-input" Text="365" /></div>
                <div class="vc-field"><label>Account Type / Status</label>
                    <asp:DropDownList ID="ddlNewStatus" runat="server" CssClass="vc-select">
                        <asp:ListItem Text="ACTIVE (Paid License)" Value="ACTIVE" />
                        <asp:ListItem Text="TRIAL (14-Day Trial)" Value="TRIAL" />
                    </asp:DropDownList>
                </div>
                <div class="vc-field"><label>Custom Username (Blank = Auto)</label><asp:TextBox ID="txtNewUser" runat="server" CssClass="vc-input" placeholder="Leave blank to auto-generate" /></div>
                <div class="vc-field vc-col-2"><label>Custom Password (Blank = Auto-Generate Strong Password)</label><asp:TextBox ID="txtNewPass" runat="server" CssClass="vc-input" TextMode="Password" placeholder="Leave blank to auto-generate" /></div>
            </div>
            <div style="margin-top:16px;">
                <asp:Button ID="btnRegisterClinic" runat="server" Text="Register Hospital &amp; Generate Credentials" CssClass="btn-primary" OnClick="btnRegisterClinic_Click" />
            </div>
        </div>

        <div class="vc-card no-print">
            <h2>2. Manage Existing Clinic / Trial License (Renew, Quotas, Reset Password, Suspend)</h2>
            <div class="vc-form-grid">
                <div class="vc-field"><label>Select Clinic / Tenant</label><asp:DropDownList ID="ddlTenant" runat="server" CssClass="vc-select" /></div>
                <div class="vc-field"><label>Assign Plan</label><asp:DropDownList ID="ddlPlan" runat="server" CssClass="vc-select" /></div>
                <div class="vc-field"><label>Extend Validity</label>
                    <asp:DropDownList ID="ddlDays" runat="server" CssClass="vc-select">
                        <asp:ListItem Text="14 Days (Trial)" Value="14" />
                        <asp:ListItem Text="30 Days (Monthly)" Value="30" />
                        <asp:ListItem Text="90 Days (Quarterly)" Value="90" />
                        <asp:ListItem Text="365 Days (Yearly)" Value="365" />
                    </asp:DropDownList>
                </div>
                <div class="vc-field"><label>Payment Reference</label><asp:TextBox ID="txtPayRef" runat="server" CssClass="vc-input" placeholder="UPI / NEFT / Razorpay" /></div>
                <div class="vc-field"><label>Update Max Users (Optional)</label><asp:TextBox ID="txtEditMaxUsers" runat="server" CssClass="vc-input" placeholder="Keep existing if blank" /></div>
                <div class="vc-field"><label>Update Max Branches (Optional)</label><asp:TextBox ID="txtEditMaxClinics" runat="server" CssClass="vc-input" placeholder="Keep existing if blank" /></div>
            </div>
            <div style="display:flex;gap:10px;margin-top:14px;flex-wrap:wrap;">
                <asp:Button ID="btnRenew" runat="server" Text="Activate / Renew &amp; Issue GST Invoice" CssClass="btn-primary" OnClick="btnRenew_Click" />
                <asp:Button ID="btnResetPwd" runat="server" Text="Reset Owner Password" CssClass="btn-secondary" OnClick="btnResetPwd_Click" />
                <asp:Button ID="btnSuspend" runat="server" Text="Suspend Clinic" CssClass="btn-secondary" OnClick="btnSuspend_Click" />
                <asp:Button ID="btnActivate" runat="server" Text="Reactivate Clinic" CssClass="btn-secondary" OnClick="btnActivate_Click" />
            </div>
        </div>

        <div class="vc-card">
            <div style="display:flex;justify-content:space-between;align-items:center;gap:12px;margin-bottom:12px;flex-wrap:wrap;">
                <h2 style="margin:0;">3. All Registered Hospitals &amp; 14-Day Trial Signups (Unified Table)</h2>
                <div style="display:flex;gap:8px;align-items:center;" class="no-print">
                    <label style="font-size:12px;font-weight:600;">Filter:</label>
                    <asp:DropDownList ID="ddlSourceFilter" runat="server" CssClass="vc-select" Width="200" AutoPostBack="true" OnSelectedIndexChanged="ddlSourceFilter_Changed">
                        <asp:ListItem Text="All Entries" Value="" />
                        <asp:ListItem Text="Admin Registered Only" Value="ADMIN" />
                        <asp:ListItem Text="14-Day Self-Trial Only" Value="SELF_TRIAL" />
                        <asp:ListItem Text="Suspended Only" Value="SUSPENDED" />
                        <asp:ListItem Text="Expired Only" Value="EXPIRED" />
                    </asp:DropDownList>
                </div>
            </div>
            <div style="overflow-x:auto;">
                <asp:GridView ID="gvTenants" runat="server" AutoGenerateColumns="true" CssClass="vc-table" />
            </div>
        </div>
    </main>
</form>
</body>
</html>