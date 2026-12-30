<%@ Page Title="Staff Management" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="StaffManagement.aspx.cs" Inherits="VetsCall.Web.Pages.Admin.StaffManagement" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card"><h2>Staff &amp; Doctors Directory</h2>
    <asp:GridView ID="gvStaff" runat="server" AutoGenerateColumns="true" CssClass="vc-table" /></div>
</asp:Content>