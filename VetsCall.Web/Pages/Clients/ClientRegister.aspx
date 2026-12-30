<%@ Page Title="Add New Client" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="ClientRegister.aspx.cs" Inherits="VetsCall.Web.Pages.Clients.ClientRegister" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card">
        <h2>Add New Client</h2>
        <div class="vc-subtitle">Saves to dbo.Clients and pins the client to the 4-row dashboard banner.</div>
        <asp:Literal ID="litStatus" runat="server" />
        <div class="vc-form-grid">
            <div class="vc-field vc-col-2">
                <label>Your Pet Clinic / Referring Clinic</label>
                <asp:DropDownList ID="ddlClinic" runat="server" CssClass="vc-select" />
            </div>
            <div class="vc-field">
                <label>Title</label>
                <asp:DropDownList ID="ddlTitle" runat="server" CssClass="vc-select">
                    <asp:ListItem Text="Mr" /><asp:ListItem Text="Mrs" /><asp:ListItem Text="Ms" /><asp:ListItem Text="Dr" />
                </asp:DropDownList>
            </div>
            <div class="vc-field">
                <label>Client GSTIN</label>
                <asp:TextBox ID="txtGstin" runat="server" CssClass="vc-input font-mono" MaxLength="15" />
            </div>

            <div class="vc-field"><label>* First Name</label><asp:TextBox ID="txtFirstName" runat="server" CssClass="vc-input" /></div>
            <div class="vc-field"><label>* Last Name</label><asp:TextBox ID="txtLastName" runat="server" CssClass="vc-input" /></div>
            <div class="vc-field vc-col-2"><label>Full Name (Other Language)</label><asp:TextBox ID="txtOtherLang" runat="server" CssClass="vc-input" /></div>

            <div class="vc-field"><label>* Primary Phone</label><asp:TextBox ID="txtPhone" runat="server" CssClass="vc-input font-mono" /></div>
            <div class="vc-field"><label>Additional Phones (,)</label><asp:TextBox ID="txtAddPhones" runat="server" CssClass="vc-input" /></div>
            <div class="vc-field"><label>Fax No</label><asp:TextBox ID="txtFax" runat="server" CssClass="vc-input" /></div>
            <div class="vc-field"><label>Occupation</label><asp:TextBox ID="txtOccupation" runat="server" CssClass="vc-input" /></div>

            <div class="vc-field"><label>Address 1</label><asp:TextBox ID="txtAddr1" runat="server" CssClass="vc-input" /></div>
            <div class="vc-field"><label>Address 2</label><asp:TextBox ID="txtAddr2" runat="server" CssClass="vc-input" /></div>
            <div class="vc-field"><label>City</label><asp:TextBox ID="txtCity" runat="server" CssClass="vc-input" Text="Mumbai" /></div>
            <div class="vc-field"><label>Zip Code</label><asp:TextBox ID="txtZip" runat="server" CssClass="vc-input font-mono" /></div>

            <div class="vc-field"><label>Guardian / Spouse</label><asp:TextBox ID="txtGuardian" runat="server" CssClass="vc-input" /></div>
            <div class="vc-field"><label>Guardian Email</label><asp:TextBox ID="txtGuardianEmail" runat="server" TextMode="Email" CssClass="vc-input" /></div>
            <div class="vc-field vc-col-2">
                <label>* Email Address (Client Portal Login)</label>
                <asp:TextBox ID="txtEmail" runat="server" TextMode="Email" CssClass="vc-input" />
                <div style="margin-top:6px;font-size:12px;">
                    <asp:CheckBox ID="chkDeclineEmail" runat="server" Text="Client declines email" /> &nbsp;&nbsp;
                    <asp:CheckBox ID="chkGenerateInternal" runat="server" Text="Generate Internal Email" />
                </div>
            </div>
            <div class="vc-field vc-col-2" style="background:#f5f3ff;border:1px solid #ddd6fe;border-radius:8px;padding:10px;">
                <asp:CheckBox ID="chkCreatePortalLogin" runat="server" Checked="true" Text="Create Pet Owner Portal Login (/Portal/MyPets.aspx)" />
                <div style="display:flex;gap:10px;margin-top:8px;">
                    <asp:TextBox ID="txtPortalUsername" runat="server" CssClass="vc-input" placeholder="Username (blank = Phone/Email)" />
                    <asp:TextBox ID="txtPortalPassword" runat="server" TextMode="Password" CssClass="vc-input" placeholder="Password (blank = Auto)" />
                </div>
            </div>
        </div>
        <div style="margin-top:16px;text-align:right;">
            <asp:Button ID="btnSaveClient" runat="server" Text="Save Client &amp; Pin to Dashboard" CssClass="btn-primary" OnClick="btnSaveClient_Click" />
        </div>
        <asp:Panel ID="pnlPortalCred" runat="server" Visible="false" style="margin-top:14px;background:#ecfdf5;border:1px solid #6ee7b7;border-radius:8px;padding:12px;">
            <asp:Literal ID="litPortalCred" runat="server" />
        </asp:Panel>
    </div>
</asp:Content>