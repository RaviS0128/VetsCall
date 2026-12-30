<%@ Page Title="Message Board" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="MessageBoard.aspx.cs" Inherits="VetsCall.Web.Pages.Home.MessageBoard" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div style="display:grid;grid-template-columns:2fr 1fr;gap:16px;">
        <div class="vc-card">
            <div style="display:flex;justify-content:space-between;align-items:center;border-bottom:1px solid #f1f5f9;padding-bottom:10px;margin-bottom:12px;">
                <h2>Vets Call — Message Board</h2>
                <div style="font-size:12px;">
                    Appointment Requests: <strong><asp:Literal ID="litApptReqs" runat="server" /></strong> ·
                    Refill Requests: <strong><asp:Literal ID="litRefillReqs" runat="server" /></strong>
                </div>
            </div>
            <div style="display:flex;gap:8px;margin-bottom:14px;">
                <asp:TextBox ID="txtNewMessage" runat="server" CssClass="vc-input" placeholder="Write clinic message or phone memo..." />
                <asp:DropDownList ID="ddlScope" runat="server" CssClass="vc-select" Width="130">
                    <asp:ListItem Value="PUBLIC" Text="Public (All)" />
                    <asp:ListItem Value="PRIVATE" Text="Private" />
                </asp:DropDownList>
                <asp:CheckBox ID="chkActionReq" runat="server" Text="Action Req" />
                <asp:Button ID="btnPost" runat="server" Text="Write Message" CssClass="btn-primary" OnClick="btnPost_Click" />
            </div>
            <asp:Repeater ID="rptMessages" runat="server">
                <ItemTemplate>
                    <div style="padding:10px 0;border-bottom:1px solid #f1f5f9;font-size:12px;">
                        <div style="display:flex;justify-content:space-between;">
                            <strong><%# Eval("SenderName") %> (<%# Eval("Scope") %>)</strong>
                            <span class="font-mono" style="color:#94a3b8;"><%# Eval("CreatedAt", "{0:dd MMM HH:mm}") %></span>
                        </div>
                        <p style="margin:4px 0;"><%# Eval("BodyText") %></p>
                        <%# Convert.ToBoolean(Eval("ActionRequired")) ? "<span style='color:#b45309;font-weight:600;'>Action Required</span>" : "" %>
                    </div>
                </ItemTemplate>
            </asp:Repeater>
        </div>

        <div class="vc-card">
            <h2 style="font-size:14px;border-bottom:1px solid #f1f5f9;padding-bottom:8px;margin-bottom:10px;">Messages from Client Portal</h2>
            <asp:Repeater ID="rptPortalMessages" runat="server">
                <ItemTemplate>
                    <div style="padding:8px 0;border-bottom:1px solid #f1f5f9;font-size:12px;">
                        <strong><%# Eval("SenderName") %></strong>
                        <div class="font-mono" style="font-size:11px;color:#94a3b8;"><%# Eval("CreatedAt", "{0:dd MMM HH:mm}") %></div>
                        <p style="margin:4px 0;color:#475569;"><%# Eval("BodyText") %></p>
                    </div>
                </ItemTemplate>
            </asp:Repeater>
        </div>
    </div>
</asp:Content>