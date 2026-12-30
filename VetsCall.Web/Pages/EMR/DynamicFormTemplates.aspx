<%@ Page Title="EMR Form Templates" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="DynamicFormTemplates.aspx.cs" Inherits="VetsCall.Web.Pages.EMR.DynamicFormTemplates" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card"><h2>Dynamic EMR Form Templates</h2>
    <asp:GridView ID="gvTpl" runat="server" AutoGenerateColumns="true" CssClass="vc-table" /></div>
</asp:Content>