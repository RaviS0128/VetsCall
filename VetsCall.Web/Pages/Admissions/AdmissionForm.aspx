<%@ Page Title="Admission Form" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="AdmissionForm.aspx.cs" Inherits="VetsCall.Web.Pages.Admissions.AdmissionForm" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card"><h2>Admit Patient (Clinical / Boarding)</h2>
    <asp:Literal ID="litStatus" runat="server" />
    <div class="vc-grid-4">
        <div><label>Cage ID</label><asp:TextBox ID="txtCageId" runat="server" CssClass="vc-input" Text="1" /></div>
        <div><label>Expected Discharge</label><asp:TextBox ID="txtDisch" runat="server" TextMode="Date" CssClass="vc-input" /></div>
        <div><label>Advance Paid (₹)</label><asp:TextBox ID="txtAdv" runat="server" CssClass="vc-input" Text="2000" /></div>
    </div>
    <div style="margin-top:10px;"><asp:Button ID="btnAdmit" runat="server" Text="Confirm Admission" CssClass="btn-primary" OnClick="btnAdmit_Click" /></div></div>
</asp:Content>