<%@ Page Title="Open Invoices & Credits" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="OpenInvoicesPayments.aspx.cs" Inherits="VetsCall.Web.Pages.Billing.OpenInvoicesPayments" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div style="display:grid;grid-template-columns:2fr 1fr;gap:16px;">
        <div class="vc-card">
            <h2>Open Invoice(s) / Payments</h2>
            <asp:Literal ID="litStatus" runat="server" />
            <asp:GridView ID="gvInvoices" runat="server" AutoGenerateColumns="false" CssClass="vc-table" OnRowCommand="gvInvoices_RowCommand">
                <Columns>
                    <asp:BoundField DataField="InvoiceNumber" HeaderText="Invoice #" />
                    <asp:BoundField DataField="InvoiceCategory" HeaderText="Type" />
                    <asp:BoundField DataField="InvoiceDate" HeaderText="Date" DataFormatString="{0:dd MMM yyyy}" />
                    <asp:BoundField DataField="GrandTotal" HeaderText="Net Total" DataFormatString="{0:N2}" ItemStyle-CssClass="num" />
                    <asp:BoundField DataField="PaidAmount" HeaderText="Paid" DataFormatString="{0:N2}" ItemStyle-CssClass="num" />
                    <asp:BoundField DataField="PaymentStatus" HeaderText="Status" />
                    <asp:ButtonField Text="Apply Full Payment" CommandName="PayFull" />
                </Columns>
            </asp:GridView>
        </div>
        <div class="vc-card">
            <h2 style="font-size:14px;">Credits Breakdown on Account</h2>
            <asp:Repeater ID="rptCredits" runat="server">
                <ItemTemplate>
                    <div style="display:flex;justify-content:space-between;padding:6px 0;border-bottom:1px solid #f1f5f9;font-size:12px;">
                        <span><%# Eval("CreditCategory") %></span>
                        <span class="font-mono">₹<%# Eval("TotalAmt", "{0:N2}") %></span>
                    </div>
                </ItemTemplate>
            </asp:Repeater>
        </div>
    </div>
</asp:Content>