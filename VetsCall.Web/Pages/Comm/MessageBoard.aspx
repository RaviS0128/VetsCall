<%@ Page Title="Staff Communication Board" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="MessageBoard.aspx.cs" Inherits="VetsCall.Web.Pages.Comm.MessageBoard" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card"><h2>Staff Alerts &amp; Audited Messages</h2>
    <asp:GridView ID="gvAlerts" runat="server" AutoGenerateColumns="true" CssClass="vc-table" /></div>
</asp:Content>