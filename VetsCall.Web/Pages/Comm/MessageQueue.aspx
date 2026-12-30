<%@ Page Title="Message Queue" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="MessageQueue.aspx.cs" Inherits="VetsCall.Web.Pages.Comm.MessageQueue" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card">
        <h2>Outbound Message Queue (Email / SMS / WhatsApp)</h2>
        <div style="display:flex;gap:10px;align-items:center;margin:12px 0;flex-wrap:wrap;">
            <asp:DropDownList ID="ddlFilter" runat="server" CssClass="vc-select" Width="150" AutoPostBack="true" OnSelectedIndexChanged="ddlFilter_Changed">
                <asp:ListItem Text="All Statuses" Value="" />
                <asp:ListItem Text="PENDING" Value="PENDING" />
                <asp:ListItem Text="SENT" Value="SENT" />
                <asp:ListItem Text="FAILED" Value="FAILED" />
            </asp:DropDownList>
            <asp:Button ID="btnProcessQueue" runat="server" Text="Process Pending Queue Now" CssClass="btn-primary" OnClick="btnProcessQueue_Click" />
            <a href="/Pages/Comm/GatewaySettings.aspx" class="btn-outline">Configure Gateways</a>
        </div>
        <asp:Literal ID="litInfo" runat="server" />
        <asp:GridView ID="gvQueue" runat="server" AutoGenerateColumns="true" CssClass="vc-table" />
    </div>
</asp:Content>