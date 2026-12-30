using System;
using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Clients
{
    public partial class ClientRegister : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "CLIENT.REGISTER.ADD";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                ddlClinic.DataSource = SqlHelper.ExecuteDataTable(
                    "SELECT ClinicID, ClinicName FROM dbo.Clinics WHERE IsActive=1 ORDER BY ClinicName", CommandType.Text);
                ddlClinic.DataTextField = "ClinicName";
                ddlClinic.DataValueField = "ClinicID";
                ddlClinic.DataBind();
                if (ddlClinic.Items.FindByValue(CurrentClinicId.ToString()) != null)
                    ddlClinic.SelectedValue = CurrentClinicId.ToString();
            }
        }

        protected void btnSaveClient_Click(object sender, EventArgs e)
        {
            if (string.IsNullOrWhiteSpace(txtFirstName.Text) || string.IsNullOrWhiteSpace(txtPhone.Text))
            {
                litStatus.Text = "<div class='vc-alert-err'>First Name and Primary Phone are required.</div>";
                return;
            }

            string finalEmail = chkGenerateInternal.Checked
                ? $"{txtFirstName.Text.Trim().ToLower()}.{DateTime.UtcNow.Ticks % 10000}@internal.vetscall.in"
                : chkDeclineEmail.Checked ? null : txtEmail.Text.Trim();

            string code = $"CL-{DateTime.UtcNow:yyyyMMdd}-{new Random().Next(100, 999)}";
            const string sql = @"
                INSERT INTO dbo.Clients
                (HomeClinicID, ClientCode, Title, FirstName, LastName, FullNameOtherLang, PhonePrimary, AdditionalPhones,
                 FaxNo, AddressLine1, AddressLine2, City, ZipCode, ClientGSTIN, GuardianName, GuardianEmail, Occupation,
                 Email, ClientDeclinesEmail, GenerateInternalEmail)
                OUTPUT INSERTED.ClientID
                VALUES
                (@Clinic, @Code, @Title, @First, @Last, @Other, @Phone, @AddPhone,
                 @Fax, @A1, @A2, @City, @Zip, @Gst, @Guard, @GuardEmail, @Occ,
                 @Email, @Decline, @AutoEmail);";

            int newClientId = Convert.ToInt32(SqlHelper.ExecuteScalar(sql, CommandType.Text,
                new SqlParameter("@Clinic", Convert.ToInt32(ddlClinic.SelectedValue)),
                new SqlParameter("@Code", code),
                new SqlParameter("@Title", ddlTitle.SelectedValue),
                new SqlParameter("@First", txtFirstName.Text.Trim()),
                new SqlParameter("@Last", txtLastName.Text.Trim()),
                new SqlParameter("@Other", txtOtherLang.Text.Trim()),
                new SqlParameter("@Phone", txtPhone.Text.Trim()),
                new SqlParameter("@AddPhone", txtAddPhones.Text.Trim()),
                new SqlParameter("@Fax", txtFax.Text.Trim()),
                new SqlParameter("@A1", txtAddr1.Text.Trim()),
                new SqlParameter("@A2", txtAddr2.Text.Trim()),
                new SqlParameter("@City", txtCity.Text.Trim()),
                new SqlParameter("@Zip", txtZip.Text.Trim()),
                new SqlParameter("@Gst", txtGstin.Text.Trim()),
                new SqlParameter("@Guard", txtGuardian.Text.Trim()),
                new SqlParameter("@GuardEmail", txtGuardianEmail.Text.Trim()),
                new SqlParameter("@Occ", txtOccupation.Text.Trim()),
                new SqlParameter("@Email", (object)finalEmail ?? DBNull.Value),
                new SqlParameter("@Decline", chkDeclineEmail.Checked),
                new SqlParameter("@AutoEmail", chkGenerateInternal.Checked)));

            Session["ActiveClientID"] = newClientId;
            litStatus.Text = $"<div class='vc-alert-ok'>Client saved (ID #{newClientId}, Code {code}) and pinned!</div>";
        }
    }
}