<%@ Page Title="EMR Timeline" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="MedicalRecordTimeline.aspx.cs" Inherits="VetsCall.Web.Pages.EMR.MedicalRecordTimeline" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-emr-layout">
        <aside class="vc-card">
            <h2 style="font-size:13px;">Problem List (POMR)</h2>
            <asp:Repeater ID="rptProblems" runat="server">
                <ItemTemplate>
                    <div style="margin:6px 0;"><a href="?recordId=<%# Eval("MedicalRecordID") %>"><%# Eval("RecordName") %></a></div>
                </ItemTemplate>
            </asp:Repeater>
            <hr style="border:none;border-top:1px solid #f1f5f9;margin:14px 0;" />
            <h2 style="font-size:13px;">Reminders</h2>
            <asp:Repeater ID="rptReminders" runat="server">
                <ItemTemplate>
                    <div style="font-size:11px;margin:6px 0;color:<%# Eval("Status").ToString() == "OVERDUE" ? "#b91c1c" : "#15803d" %>;">
                        <strong><%# Eval("Status") %></strong> · <%# Eval("DueDate", "{0:dd MMM yyyy}") %><br /><%# Eval("ReminderTitle") %>
                    </div>
                </ItemTemplate>
            </asp:Repeater>
            <hr style="border:none;border-top:1px solid #f1f5f9;margin:14px 0;" />
            <a href="~/Pages/EMR/ExamCharts.aspx" runat="server" class="btn-secondary" style="width:100%;text-align:center;">Open Eye / Body / Dental Charts</a>
        </aside>

        <section class="vc-card">
            <h2>Common Patient Medical Record · Active</h2>
            <div class="vc-subtitle">Badges: COM · ATT · PLA · DIA · EXA · HIS · MSG · ASM · MED · DSG · ANA · OPE · ADF</div>
            <asp:Repeater ID="rptTimeline" runat="server">
                <ItemTemplate>
                    <div class="vc-event">
                        <div class="vc-badge"><%# Eval("BadgeCode") %></div>
                        <div>
                            <div style="font-weight:700;"><%# Eval("VisitDate", "{0:ddd, dd MMM yyyy HH:mm}") %> · <%# Eval("EntryType") %></div>
                            <div style="font-size:11px;color:#64748b;">A: <%# Eval("AuthorName") %> | C: <%# Eval("ClinicianName") %></div>
                            <p style="margin:6px 0;"><%# Eval("ContentText") %></p>
                        </div>
                    </div>
                </ItemTemplate>
            </asp:Repeater>
        </section>
    </div>
</asp:Content>