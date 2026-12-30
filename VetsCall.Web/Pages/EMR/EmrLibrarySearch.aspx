<%@ Page Title="EMR & Library Search" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="EmrLibrarySearch.aspx.cs" Inherits="VetsCall.Web.Pages.EMR.EmrLibrarySearch" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card"><h2>Search EMRs &amp; Resource Library</h2>
    <div style="display:flex;gap:8px;margin-bottom:12px;">
        <asp:TextBox ID="txtKw" runat="server" CssClass="vc-input" placeholder="Search complaint, diagnosis, SOP..." />
        <asp:Button ID="btnSearch" runat="server" Text="Search" CssClass="btn-primary" OnClick="btnSearch_Click" />
    </div>
    <asp:GridView ID="gvLib" runat="server" AutoGenerateColumns="true" CssClass="vc-table" /></div>
</asp:Content>