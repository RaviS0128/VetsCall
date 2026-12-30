<%@ Page Title="Goods & Services Master" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="GoodsServicesMaster.aspx.cs" Inherits="VetsCall.Web.Pages.Billing.GoodsServicesMaster" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card">
        <h2>Add New Service / Good (HSN / SAC)</h2>
        <div class="vc-subtitle">Entries saved here appear immediately in Plan Builder and OTC POS dropdowns.</div>
        <asp:Literal ID="litStatus" runat="server" />
        <div class="vc-form-grid">
            <div class="vc-field"><label>Item Code (SKU) *</label><asp:TextBox ID="txtItemCode" runat="server" CssClass="vc-input" placeholder="e.g. SRV-XRAY01" /></div>
            <div class="vc-field vc-col-2"><label>Item Name *</label><asp:TextBox ID="txtItemName" runat="server" CssClass="vc-input" placeholder="e.g. Digital X-Ray Chest" /></div>
            <div class="vc-field"><label>Item Type *</label>
                <asp:DropDownList ID="ddlItemType" runat="server" CssClass="vc-select">
                    <asp:ListItem Text="SERVICE" Value="SERVICE" />
                    <asp:ListItem Text="GOODS" Value="GOODS" />
                    <asp:ListItem Text="EDUCATION" Value="EDUCATION" />
                    <asp:ListItem Text="CONSENT" Value="CONSENT" />
                </asp:DropDownList>
            </div>
            <div class="vc-field"><label>Category *</label><asp:TextBox ID="txtCategory" runat="server" CssClass="vc-input" Text="Consultation" /></div>
            <div class="vc-field"><label>HSN / SAC Code *</label><asp:TextBox ID="txtHsnSac" runat="server" CssClass="vc-input" Text="999311" /></div>
            <div class="vc-field"><label>GST Rate (%)</label>
                <asp:DropDownList ID="ddlGstRate" runat="server" CssClass="vc-select">
                    <asp:ListItem Text="0%" Value="0" />
                    <asp:ListItem Text="5%" Value="5" />
                    <asp:ListItem Text="12%" Value="12" />
                    <asp:ListItem Text="18%" Value="18" />
                    <asp:ListItem Text="28%" Value="28" />
                </asp:DropDownList>
            </div>
            <div class="vc-field"><label>Unit Fee (Rs.) *</label><asp:TextBox ID="txtUnitFee" runat="server" CssClass="vc-input font-mono" Text="0.00" /></div>
            <div class="vc-field"><label>Service Fee (Rs.)</label><asp:TextBox ID="txtServiceFee" runat="server" CssClass="vc-input font-mono" Text="0.00" /></div>
            <div class="vc-field" style="display:flex;align-items:center;gap:12px;grid-column:span 3;flex-wrap:wrap;padding-top:16px;">
                <asp:CheckBox ID="chkInclusiveTax" runat="server" Checked="true" Text="MRP Inclusive of Tax" />
                <asp:CheckBox ID="chkInventory" runat="server" Text="Track Inventory (FIFO)" />
                <asp:CheckBox ID="chkDrug" runat="server" Text="Is Drug" />
                <asp:CheckBox ID="chkVaccine" runat="server" Text="Is Vaccine" />
                <asp:CheckBox ID="chkLab" runat="server" Text="Is Lab Item" />
            </div>
        </div>
        <div style="margin-top:14px;">
            <asp:Button ID="btnSaveItem" runat="server" Text="+ Save Service / Good" CssClass="btn-primary" OnClick="btnSaveItem_Click" />
        </div>
    </div>

    <div class="vc-card">
        <h2>Goods &amp; Services Catalog (Active Items)</h2>
        <asp:GridView ID="gvItems" runat="server" AutoGenerateColumns="true" CssClass="vc-table" />
    </div>
</asp:Content>