<%@ Page Title="User Clinic Mapping" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="UserClinicMapping.aspx.cs" Inherits="VetsCall.Web.Pages.Admin.UserClinicMapping" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card"><h2>Multi-Clinic Staff Access Mapping</h2>
    <asp:GridView ID="gvMap" runat="server" AutoGenerateColumns="true" CssClass="vc-table" /></div>
</asp:Content>