<%@ Page Title="Treatment Plan Builder" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="PlanBuilder.aspx.cs" Inherits="VetsCall.Web.Pages.Billing.PlanBuilder" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card">
        <h2>Treatment Plan Builder — (Qty × Unit Rs.) + Fee Rs.</h2>
        <div class="vc-subtitle">Auto-splits into 2 GST invoices (Services SAC &amp; Goods HSN) + deducts FIFO batch stock on checkout.</div>
        <asp:Literal ID="litStatus" runat="server" />
        <div style="display:flex;gap:8px;margin-bottom:14px;">
            <asp:DropDownList ID="ddlItem" runat="server" CssClass="vc-select" Width="320" />
            <asp:TextBox ID="txtQty" runat="server" CssClass="vc-input font-mono" Width="80" Text="1" />
            <asp:Button ID="btnAddLine" runat="server" Text="+ Add Item" CssClass="btn-secondary" OnClick="btnAddLine_Click" />
            <asp:Button ID="btnCheckoutGst" runat="server" Text="Generate Split GST Invoices" CssClass="btn-primary" OnClick="btnCheckoutGst_Click" />
        </div>
        <asp:GridView ID="gvPlanLines" runat="server" AutoGenerateColumns="false" CssClass="vc-table" OnRowCommand="gvPlanLines_RowCommand">
            <Columns>
                <asp:BoundField DataField="ItemName" HeaderText="Service / Good" />
                <asp:BoundField DataField="ItemType" HeaderText="GST Bucket" />
                <asp:BoundField DataField="HsnSacCode" HeaderText="HSN/SAC" />
                <asp:BoundField DataField="Quantity" HeaderText="Qty" DataFormatString="{0:N2}" ItemStyle-CssClass="num" />
                <asp:BoundField DataField="UnitFee" HeaderText="Unit Rs." DataFormatString="{0:N2}" ItemStyle-CssClass="num" />
                <asp:BoundField DataField="ServiceFee" HeaderText="Fee Rs." DataFormatString="{0:N2}" ItemStyle-CssClass="num" />
                <asp:BoundField DataField="LineTotal" HeaderText="Total Rs." DataFormatString="{0:N2}" ItemStyle-CssClass="num" />
                <asp:ButtonField Text="Remove" CommandName="RemoveRow" />
            </Columns>
        </asp:GridView>
        <div style="margin-top:12px;text-align:right;font-weight:700;" class="num">
            Plan Total: ₹<asp:Literal ID="litPlanTotal" runat="server" Text="0.00" />
        </div>
    </div>
</asp:Content>