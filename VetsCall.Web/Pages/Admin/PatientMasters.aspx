<%@ Page Title="Patient Masters" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="PatientMasters.aspx.cs" Inherits="VetsCall.Web.Pages.Admin.PatientMasters" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card"><h2>Species &amp; Breeds Master</h2>
    <asp:GridView ID="gvMaster" runat="server" AutoGenerateColumns="true" CssClass="vc-table" /></div>
</asp:Content>