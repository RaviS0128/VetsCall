<%@ Page Title="Pending Labs Queue" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="PendingLabsQueue.aspx.cs" Inherits="VetsCall.Web.Pages.Labs.PendingLabsQueue" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card"><h2>Pending Lab Orders &amp; External Equipment Queue</h2>
    <asp:GridView ID="gvLabs" runat="server" AutoGenerateColumns="false" DataKeyNames="LabOrderID" CssClass="vc-table" OnRowCommand="gvLabs_RowCommand">
        <Columns><asp:BoundField DataField="RequisitionId" HeaderText="Req ID" /><asp:BoundField DataField="Status" HeaderText="Status" /><asp:ButtonField Text="Approve &amp; Post" CommandName="Approve" /></Columns>
    </asp:GridView></div>
</asp:Content>