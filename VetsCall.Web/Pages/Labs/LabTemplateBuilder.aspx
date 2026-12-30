<%@ Page Title="Lab Template Builder" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="LabTemplateBuilder.aspx.cs" Inherits="VetsCall.Web.Pages.Labs.LabTemplateBuilder" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card"><h2>Lab &amp; Histopathology Templates</h2>
    <asp:GridView ID="gvTpl" runat="server" AutoGenerateColumns="true" CssClass="vc-table" /></div>
</asp:Content>