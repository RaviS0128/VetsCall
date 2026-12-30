<%@ Page Title="Reminder Tracker" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="ReminderTracker.aspx.cs" Inherits="VetsCall.Web.Pages.Compliance.ReminderTracker" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card"><h2>Vaccine &amp; Health Reminders Due (Next 45 Days)</h2>
    <asp:GridView ID="gvDue" runat="server" AutoGenerateColumns="true" CssClass="vc-table" /></div>
</asp:Content>