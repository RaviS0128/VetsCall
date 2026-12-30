<%@ Page Title="Invoice Checkout" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="InvoiceCheckout.aspx.cs" Inherits="VetsCall.Web.Pages.Billing.InvoiceCheckout" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card">
        <h2>Multi-Tender Payment Checkout</h2>
        <asp:Literal ID="litStatus" runat="server" />
        <div class="vc-grid-4">
            <div><label>Invoice ID</label><asp:TextBox ID="txtInvoiceId" runat="server" CssClass="vc-input" /></div>
            <div><label>Mode</label><asp:DropDownList ID="ddlMode" runat="server" CssClass="vc-select"><asp:ListItem>UPI</asp:ListItem><asp:ListItem>CASH</asp:ListItem><asp:ListItem>CARD</asp:ListItem><asp:ListItem>MEMBERSHIP</asp:ListItem></asp:DropDownList></div>
            <div><label>Amount (₹)</label><asp:TextBox ID="txtAmount" runat="server" CssClass="vc-input" /></div>
            <div><label>Ref No.</label><asp:TextBox ID="txtRef" runat="server" CssClass="vc-input" /></div>
        </div>
        <div style="margin-top:12px;"><asp:Button ID="btnPay" runat="server" Text="Post Payment" CssClass="btn-primary" OnClick="btnPay_Click" /></div>
    </div>
</asp:Content>