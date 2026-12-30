<%@ Page Title="POMR Folders" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="MedicalRecordFolder.aspx.cs" Inherits="VetsCall.Web.Pages.EMR.MedicalRecordFolder" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card"><h2>POMR Medical Record Folders</h2>
    <asp:GridView ID="gvFolders" runat="server" AutoGenerateColumns="true" CssClass="vc-table" /></div>
</asp:Content>