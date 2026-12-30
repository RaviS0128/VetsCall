<%@ Page Title="Exam Visual Charts" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="ExamCharts.aspx.cs" Inherits="VetsCall.Web.Pages.EMR.ExamCharts" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card">
        <h2>Interactive Eye / Body / Dental Exam Charts</h2>
        <div class="vc-subtitle">Draw lesions directly on the clinical template and save PNG permanently into the patient EMR.</div>
        <asp:Literal ID="litStatus" runat="server" />
        <div style="display:flex;gap:8px;margin-bottom:12px;">
            <button type="button" class="btn-secondary" onclick="loadChart('EYE')">Eye Chart</button>
            <button type="button" class="btn-secondary" onclick="loadChart('BODY')">Body Chart</button>
            <button type="button" class="btn-secondary" onclick="loadChart('DENTAL')">Dental Chart</button>
            <button type="button" class="btn-secondary" onclick="pen='#dc2626'">Red Pen</button>
            <button type="button" class="btn-secondary" onclick="pen='#2563eb'">Blue Pen</button>
            <button type="button" class="btn-secondary" onclick="loadChart(currentKind)">Reset</button>
        </div>
        <canvas id="chartCanvas" width="640" height="320" style="border:1px solid #cbd5e1;border-radius:8px;cursor:crosshair;max-width:100%;"></canvas>
        <asp:HiddenField ID="hfChartType" runat="server" Value="EYE" />
        <asp:HiddenField ID="hfImageBase64" runat="server" />
        <div style="display:flex;gap:10px;margin-top:12px;">
            <asp:TextBox ID="txtNotes" runat="server" CssClass="vc-input" placeholder="Exam finding notes..." />
            <asp:Button ID="btnSaveChart" runat="server" Text="Save Chart to EMR" CssClass="btn-primary" OnClientClick="captureCanvas();" OnClick="btnSaveChart_Click" />
        </div>
    </div>
    <script>
        var c = document.getElementById('chartCanvas'), ctx = c.getContext('2d'), drawing = false, pen = '#dc2626', currentKind = 'EYE';
        function loadChart(kind) {
            currentKind = kind;
            document.getElementById('<%= hfChartType.ClientID %>').value = kind;
            ctx.fillStyle = '#fff'; ctx.fillRect(0,0,c.width,c.height);
            ctx.strokeStyle = '#334155'; ctx.fillStyle = '#0f172a'; ctx.lineWidth = 1.6; ctx.font = '12px monospace'; ctx.textAlign = 'center';
            ctx.fillText(kind + ' CLINICAL TEMPLATE', c.width/2, 28);
            ctx.strokeRect(40, 46, c.width - 80, c.height - 80);
        }
        c.onmousedown = function(e){ drawing=true; ctx.strokeStyle=pen; ctx.lineWidth=3; ctx.beginPath(); ctx.moveTo(e.offsetX, e.offsetY); };
        c.onmousemove = function(e){ if(!drawing) return; ctx.lineTo(e.offsetX, e.offsetY); ctx.stroke(); };
        window.onmouseup = function(){ drawing=false; };
        function captureCanvas(){ document.getElementById('<%= hfImageBase64.ClientID %>').value = c.toDataURL('image/png'); }
        loadChart('EYE');
    </script>
</asp:Content>