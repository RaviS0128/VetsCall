<%@ Page Title="Quick Register" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="QuickRegister.aspx.cs" Inherits="VetsCall.Web.Pages.Clients.QuickRegister" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card">
        <h2>Quick Client &amp; Patient Registration</h2>
        <asp:Literal ID="litStatus" runat="server" />
        <div class="vc-grid-4">
            <div><label>Owner First Name *</label><asp:TextBox ID="txtFirstName" runat="server" CssClass="vc-input" /></div>
            <div><label>Last Name</label><asp:TextBox ID="txtLastName" runat="server" CssClass="vc-input" /></div>
            <div><label>Primary Phone *</label><asp:TextBox ID="txtPhone" runat="server" CssClass="vc-input" /></div>
            <div><label>Email</label><asp:TextBox ID="txtEmail" runat="server" CssClass="vc-input" /></div>
            <div><label>Patient Name *</label><asp:TextBox ID="txtPatientName" runat="server" CssClass="vc-input" /></div>
            <div><label>Species</label><asp:DropDownList ID="ddlSpecies" runat="server" CssClass="vc-select" /></div>
            <div><label>Gender</label><asp:DropDownList ID="ddlGender" runat="server" CssClass="vc-select"><asp:ListItem>Male</asp:ListItem><asp:ListItem>Female</asp:ListItem></asp:DropDownList></div>
            <div><label>Weight (kg)</label><asp:TextBox ID="txtWeight" runat="server" CssClass="vc-input" Text="10" /></div>
        </div>
        <div style="margin-top:16px;text-align:right;">
            <asp:Button ID="btnSaveBook" runat="server" Text="Save &amp; Open Scheduler" CssClass="btn-primary" OnClick="btnSaveBook_Click" />
        </div>
    </div>
</asp:Content>