using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.Security;
using System.Web.UI;
using VetsCall.DAL;

namespace VetsCall.Web
{
    public partial class SiteMaster : MasterPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            litServerTime.Text = DateTime.Now.ToString("dd MMM yyyy HH:mm");
            litCurrentUser.Text = Convert.ToString(Session["FullName"] ?? "Staff");

            string tenantName = Convert.ToString(Session["TenantName"] ?? "Vets Call");
            string tenantCode = Convert.ToString(Session["TenantCode"] ?? "");
            litTenantBadge.Text = string.IsNullOrEmpty(tenantCode)
                ? Server.HtmlEncode(tenantName)
                : Server.HtmlEncode(tenantName) + " <small style='font-weight:500;color:#64748b;'>(" + Server.HtmlEncode(tenantCode) + ")</small>";

            string logoUrl = Convert.ToString(Session["TenantLogoUrl"] ?? "");
            if (!string.IsNullOrEmpty(logoUrl))
            {
                imgTenantLogo.ImageUrl = ResolveUrl(logoUrl);
                imgTenantLogo.Visible = true;
            }
            else
            {
                imgTenantLogo.Visible = false;
            }

            //lnkSaasAdmin.Visible = Convert.ToBoolean(Session["IsPlatformAdmin"] ?? false);

            if (!IsPostBack)
            {
                BindUserClinics();
                BindActiveBanner();
            }
        }

        private void BindUserClinics()
        {
            int userId = Convert.ToInt32(Session["UserID"] ?? 0);
            int groupId = Convert.ToInt32(Session["ClinicGroupID"] ?? 0);
            bool isPlatformAdmin = Convert.ToBoolean(Session["IsPlatformAdmin"] ?? false);

            const string sql = @"
                SELECT c.ClinicID, c.ClinicName
                FROM dbo.Clinics c
                INNER JOIN dbo.UserClinicAccess uca ON uca.ClinicID = c.ClinicID
                WHERE uca.UserID = @UserID AND c.IsActive = 1
                  AND (@IsAdmin = 1 OR @GroupID = 0 OR c.ClinicGroupID = @GroupID)
                ORDER BY c.ClinicName;";

            DataTable dt = SqlHelper.ExecuteDataTable(sql, CommandType.Text,
                new SqlParameter("@UserID", userId),
                new SqlParameter("@GroupID", groupId),
                new SqlParameter("@IsAdmin", isPlatformAdmin ? 1 : 0));
            ddlActiveClinic.DataSource = dt;
            ddlActiveClinic.DataTextField = "ClinicName";
            ddlActiveClinic.DataValueField = "ClinicID";
            ddlActiveClinic.DataBind();

            string activeClinic = Convert.ToString(Session["ActiveClinicID"]);
            if (!string.IsNullOrEmpty(activeClinic) && ddlActiveClinic.Items.FindByValue(activeClinic) != null)
                ddlActiveClinic.SelectedValue = activeClinic;
        }

        private void BindActiveBanner()
        {
            if (Session["ActiveClientID"] == null) { pnlActiveBanner.Visible = false; return; }
            int clientId = Convert.ToInt32(Session["ActiveClientID"]);

            DataTable dtC = SqlHelper.ExecuteDataTable(
                "SELECT ClientID, FirstName, LastName, PhonePrimary, Email, CurrentBalance FROM dbo.Clients WHERE ClientID=@ID",
                CommandType.Text, new SqlParameter("@ID", clientId));

            if (dtC.Rows.Count == 0) return;
            var r = dtC.Rows[0];
            litBannerClient.Text = $"{r["FirstName"]} {r["LastName"]} ({r["ClientID"]}) · H: {r["PhonePrimary"]} · {r["Email"]}";
            litBannerBalance.Text = $"₹{Convert.ToDecimal(r["CurrentBalance"]):N2}";
            pnlActiveBanner.Visible = true;

            if (Session["ActivePatientID"] != null)
            {
                int patId = Convert.ToInt32(Session["ActivePatientID"]);
                DataTable dtP = SqlHelper.ExecuteDataTable(@"
                    SELECT p.PatientID, p.PatientName, s.SpeciesName, b.BreedName, p.Gender, p.CurrentWeightKg, p.WeightUnit
                    FROM dbo.Patients p
                    INNER JOIN dbo.MasterSpecies s ON s.SpeciesID = p.SpeciesID
                    LEFT JOIN dbo.MasterBreeds b ON b.BreedID = p.BreedID
                    WHERE p.PatientID = @ID", CommandType.Text, new SqlParameter("@ID", patId));
                if (dtP.Rows.Count > 0)
                {
                    var p = dtP.Rows[0];
                    litBannerPatient.Text = $"<strong>{p["PatientName"]}</strong> ({p["PatientID"]}) · {p["SpeciesName"]} · {p["BreedName"]} · {p["Gender"]} · {p["CurrentWeightKg"]} {p["WeightUnit"]}";
                }
            }
        }

        protected void ddlActiveClinic_Changed(object sender, EventArgs e)
        {
            Session["ActiveClinicID"] = Convert.ToInt32(ddlActiveClinic.SelectedValue);
            Response.Redirect(Request.RawUrl, false);
        }

        protected void btnGlobalSearch_Click(object sender, EventArgs e)
        {
            string q = Server.UrlEncode(txtGlobalSearch.Text.Trim());
            Response.Redirect($"~/Pages/Clients/ClientRegister.aspx?q={q}", false);
        }

        protected void lnkLogout_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();
            FormsAuthentication.SignOut();
            Response.Redirect("~/Login.aspx", true);
        }
    }
}