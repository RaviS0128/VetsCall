<%@ Page Title="Portal Requests" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="PortalRequests.aspx.cs" Inherits="VetsCall.Web.Pages.Appointments.PortalRequests" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card">
        <h2>Online Portal Appointment &amp; Refill Requests</h2>
        <asp:GridView ID="gvReq" runat="server" AutoGenerateColumns="true" CssClass="vc-table" />
    </div>
</asp:Content>