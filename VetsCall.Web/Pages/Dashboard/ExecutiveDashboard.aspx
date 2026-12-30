<%@ Page Title="KPI Dashboard" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="ExecutiveDashboard.aspx.cs" Inherits="VetsCall.Web.Pages.Dashboard.ExecutiveDashboard" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-kpi-grid">
        <div class="vc-kpi-box">New Clients<div class="vc-kpi-val"><asp:Literal ID="litClients" runat="server" /></div></div>
        <div class="vc-kpi-box">New Patients<div class="vc-kpi-val"><asp:Literal ID="litPatients" runat="server" /></div></div>
        <div class="vc-kpi-box">Appointments<div class="vc-kpi-val"><asp:Literal ID="litAppts" runat="server" /></div></div>
        <div class="vc-kpi-box">Vaccines Due (30d)<div class="vc-kpi-val"><asp:Literal ID="litVaccines" runat="server" /></div></div>
        <div class="vc-kpi-box">In-Patients<div class="vc-kpi-val"><asp:Literal ID="litIpd" runat="server" /></div></div>
    </div>
    <div class="vc-card">
        <h2>Stock at Near Expiry (Next 1 Month)</h2>
        <asp:GridView ID="gvExpiry" runat="server" AutoGenerateColumns="false" CssClass="vc-table">
            <Columns>
                <asp:BoundField DataField="ItemName" HeaderText="Goods" />
                <asp:BoundField DataField="QtyOnHand" HeaderText="On-Hand Qty" ItemStyle-CssClass="num" />
                <asp:BoundField DataField="BatchNumber" HeaderText="Lot #" />
                <asp:BoundField DataField="ExpiryDate" HeaderText="Expiry Date" DataFormatString="{0:dd MMM yyyy}" />
            </Columns>
        </asp:GridView>
    </div>
</asp:Content>