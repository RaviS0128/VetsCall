<%@ Page Title="Book Appointment" Language="C#" MasterPageFile="~/Controls/PortalMaster.master" AutoEventWireup="true"
    CodeBehind="BookAppointment.aspx.cs" Inherits="VetsCall.Web.Portal.BookAppointment" %>
<asp:Content ID="Main" ContentPlaceHolderID="PortalContent" runat="server">
    <div class="vc-card"><h2>Request Online Appointment</h2><asp:Literal ID="litStatus" runat="server" />
    <asp:TextBox ID="txtDate" runat="server" TextMode="DateTimeLocal" CssClass="vc-input" />
    <asp:TextBox ID="txtReason" runat="server" CssClass="vc-input" placeholder="Reason for visit" style="margin-left:8px;width:280px;" />
    <asp:Button ID="btnReq" runat="server" Text="Submit Request" CssClass="btn-primary" OnClick="btnReq_Click" style="margin-left:8px;" /></div>
</asp:Content>