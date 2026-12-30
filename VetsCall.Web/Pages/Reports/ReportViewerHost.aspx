<%@ Page Title="Report Viewer" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="ReportViewerHost.aspx.cs" Inherits="VetsCall.Web.Pages.Reports.ReportViewerHost" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card"><h2>Financial Snapshot Report Viewer</h2>
    <asp:GridView ID="gvReport" runat="server" AutoGenerateColumns="true" CssClass="vc-table" /></div>
</asp:Content>