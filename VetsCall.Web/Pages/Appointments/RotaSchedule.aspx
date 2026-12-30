<%@ Page Title="Staff Rota" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="RotaSchedule.aspx.cs" Inherits="VetsCall.Web.Pages.Appointments.RotaSchedule" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card">
        <h2>Staff Rota Schedule</h2>
        <asp:GridView ID="gvRota" runat="server" AutoGenerateColumns="true" CssClass="vc-table" />
    </div>
</asp:Content>