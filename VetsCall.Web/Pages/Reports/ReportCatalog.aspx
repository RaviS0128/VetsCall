<%@ Page Title="Report Catalog" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="ReportCatalog.aspx.cs" Inherits="VetsCall.Web.Pages.Reports.ReportCatalog" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card"><h2>BI Report Catalog (100+ Reports)</h2>
    <asp:GridView ID="gvCat" runat="server" AutoGenerateColumns="true" CssClass="vc-table" /></div>
</asp:Content>