<%@ Page Title="Client / Patient Dashboard" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="ClientPatientDashboard.aspx.cs" Inherits="VetsCall.Web.Pages.Dashboard.ClientPatientDashboard" %>
<%@ Register Src="~/Controls/ClientHeaderRow.ascx" TagPrefix="vc" TagName="ClientRow" %>
<%@ Register Src="~/Controls/PatientHeaderRow.ascx" TagPrefix="vc" TagName="PatientRow" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card">
        <vc:ClientRow ID="ctrlClient" runat="server" />
        <vc:PatientRow ID="ctrlPatient" runat="server" />
        <div style="margin-top:14px;">
            <h3>Recent Account Ledger</h3>
            <asp:GridView ID="gvLedger" runat="server" AutoGenerateColumns="true" CssClass="vc-table" />
        </div>
    </div>
</asp:Content>