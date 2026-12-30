<%@ Control Language="C#" AutoEventWireup="true" CodeBehind="CallMemoModal.ascx.cs" Inherits="VetsCall.Web.Pages.Comm.CallMemoModal" %>
<div class="vc-card"><h3>Log Client Phone Call Memo</h3>
    <asp:TextBox ID="txtMemo" runat="server" TextMode="MultiLine" Rows="3" CssClass="vc-input" style="width:100%;" />
    <asp:Button ID="btnLogMemo" runat="server" Text="Save Call Memo" CssClass="btn-primary" OnClick="btnLogMemo_Click" style="margin-top:8px;" />
</div>