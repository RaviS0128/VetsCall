<%@ Page Title="Configure Roles" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="ConfigureRoles.aspx.cs" Inherits="VetsCall.Web.Pages.Admin.ConfigureRoles" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card">
        <h2>Configure User Roles &amp; Dashboard Links</h2>
        <asp:DropDownList ID="ddlRoles" runat="server" CssClass="vc-select" Width="220" AutoPostBack="true" OnSelectedIndexChanged="ddlRoles_Changed" />
        <asp:Literal ID="litStatus" runat="server" />
        <asp:GridView ID="gvPerms" runat="server" AutoGenerateColumns="false" CssClass="vc-table" DataKeyNames="MenuID" style="margin-top:12px;">
            <Columns>
                <asp:BoundField DataField="DisplayName" HeaderText="Menu / Dashboard Link" />
                <asp:TemplateField HeaderText="Can View"><ItemTemplate><asp:CheckBox ID="chkView" runat="server" Checked='<%# Eval("CanView") %>' /></ItemTemplate></asp:TemplateField>
                <asp:TemplateField HeaderText="Can Add"><ItemTemplate><asp:CheckBox ID="chkAdd" runat="server" Checked='<%# Eval("CanAdd") %>' /></ItemTemplate></asp:TemplateField>
                <asp:TemplateField HeaderText="Can Edit"><ItemTemplate><asp:CheckBox ID="chkEdit" runat="server" Checked='<%# Eval("CanEdit") %>' /></ItemTemplate></asp:TemplateField>
            </Columns>
        </asp:GridView>
        <div style="margin-top:12px;text-align:right;">
            <asp:Button ID="btnSavePerms" runat="server" Text="Save Role Permissions" CssClass="btn-primary" OnClick="btnSavePerms_Click" />
        </div>
    </div>
</asp:Content>