<%@ Page Title="Roles & Permissions" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="RolesAndPermissions.aspx.cs" Inherits="VetsCall.Web.Pages.Admin.RolesAndPermissions" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card"><h2>Roles &amp; Permissions Matrix</h2>
    <asp:GridView ID="gvRoles" runat="server" AutoGenerateColumns="true" CssClass="vc-table" /></div>
</asp:Content>