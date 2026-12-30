<%@ Page Title="Email Templates" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="EmailTemplates.aspx.cs" Inherits="VetsCall.Web.Pages.Admin.EmailTemplates" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card"><h2>Email Templates (Merge Tags)</h2>
    <asp:GridView ID="gvEmail" runat="server" AutoGenerateColumns="true" CssClass="vc-table" /></div>
</asp:Content>