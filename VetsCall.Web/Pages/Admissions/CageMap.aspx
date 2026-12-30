<%@ Page Title="Cage Map" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="CageMap.aspx.cs" Inherits="VetsCall.Web.Pages.Admissions.CageMap" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card"><h2>Cage Allocation Map (120-Day View)</h2>
    <asp:GridView ID="gvCages" runat="server" AutoGenerateColumns="true" CssClass="vc-table" /></div>
</asp:Content>