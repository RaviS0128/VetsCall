<%@ Page Title="IPD Whiteboard" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="Whiteboard.aspx.cs" Inherits="VetsCall.Web.Pages.Admissions.Whiteboard" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <h2 style="margin-bottom:12px;">Admission Electronic Whiteboard (TV Auto-Refresh)</h2>
    <div class="vc-wb-grid">
        <asp:Repeater ID="rptWhiteboard" runat="server">
            <ItemTemplate>
                <div class="vc-wb-card">
                    <div class="vc-wb-hdr">
                        <span><%# Eval("OwnerName") %>, <%# Eval("PatientName") %></span>
                        <span style="color:#4c1d95;"><%# Eval("CageNumber") %></span>
                    </div>
                    <div class="vc-wb-body">
                        <div class="font-mono"><%# Eval("WeightKg") %> KG<br /><%# Eval("ClinicalCondition") %></div>
                        <div>
                            <strong>Pending Rx</strong>
                            <div class="tx-pending"><%# Eval("PendingCount") %> due tasks</div>
                        </div>
                        <div>
                            <strong>Completed</strong>
                            <div class="tx-done"><%# Eval("DoneCount") %> done today</div>
                        </div>
                    </div>
                </div>
            </ItemTemplate>
        </asp:Repeater>
    </div>
</asp:Content>