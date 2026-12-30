<%@ Page Title="GSTR Export" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="GstrExport.aspx.cs" Inherits="VetsCall.Web.Pages.Reports.GstrExport" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card"><h2>GSTR-1 HSN / SAC Summary Export</h2>
    <asp:GridView ID="gvGstr" runat="server" AutoGenerateColumns="true" CssClass="vc-table" /></div>
</asp:Content>