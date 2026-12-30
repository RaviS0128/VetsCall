<%@ Page Title="Appointment Scheduler" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="Scheduler.aspx.cs" Inherits="VetsCall.Web.Pages.Appointments.Scheduler" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card">
        <h2>Appointment Scheduler</h2>
        <asp:Literal ID="litStatus" runat="server" />
        <div class="vc-grid-4">
            <div><label>Doctor</label><asp:DropDownList ID="ddlDoctor" runat="server" CssClass="vc-select" /></div>
            <div><label>Start Date/Time</label><asp:TextBox ID="txtStart" runat="server" TextMode="DateTimeLocal" CssClass="vc-input" /></div>
            <div><label>Duration (mins)</label><asp:TextBox ID="txtMins" runat="server" Text="20" CssClass="vc-input" /></div>
            <div><label>Reason</label><asp:TextBox ID="txtReason" runat="server" CssClass="vc-input" /></div>
        </div>
        <div style="margin-top:12px;"><asp:Button ID="btnBook" runat="server" Text="Book Slot" CssClass="btn-primary" OnClick="btnBook_Click" /></div>
    </div>
</asp:Content>