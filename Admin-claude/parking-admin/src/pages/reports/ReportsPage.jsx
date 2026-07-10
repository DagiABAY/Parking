import {
  Alert,
  Box,
  Button,
  Card,
  Grid,
  Stack,
  Typography,
} from "@mui/material";
import RefreshRoundedIcon from "@mui/icons-material/RefreshRounded";
import LocalParkingRoundedIcon from "@mui/icons-material/LocalParkingRounded";
import PaymentRoundedIcon from "@mui/icons-material/PaymentRounded";
import BarChartRoundedIcon from "@mui/icons-material/BarChartRounded";
import HistoryRoundedIcon from "@mui/icons-material/HistoryRounded";
import CheckCircleRoundedIcon from "@mui/icons-material/CheckCircleRounded";
import CancelRoundedIcon from "@mui/icons-material/CancelRounded";
// import DirectionsCarFilledRoundedIcon from "@mui/icons-material/DirectionsCarFilledRoundedIcon";

import AccessTimeRoundedIcon from "@mui/icons-material/AccessTimeRounded";
import { useAuth } from "../../context/AuthContext";
import { useReports } from "../../hooks/useReports";
import StatCard from "../../components/dashboard/StatCard";
import DashboardSkeleton from "../../components/dashboard/DashboardSkeleton";
import { formatNumber } from "../../utils/format";
import ReportsTable from "../../components/reports/ReportsTable";

export default function ReportsPage() {
  const { user } = useAuth();
  const { revenues, sessions, lots, isLoading, error, refetch } = useReports();

  const averageDuration =
    sessions?.averageParkingDurationMinutes != null
      ? `${sessions.averageParkingDurationMinutes.toFixed(2)} min`
      : "—";

  return (
    <Box>
      <Stack
        direction={{ xs: "column", sm: "row" }}
        justifyContent="space-between"
        alignItems={{ sm: "center" }}
        spacing={1}
        sx={{ mb: 4 }}
      >
        <Box>
          <Typography variant="h4" sx={{ mb: 0.5 }}>
            Reports{user?.fullName ? `, ${user.fullName}` : ""}
          </Typography>
          <Typography variant="body2" color="text.secondary">
            Here's overall reports.
          </Typography>
        </Box>
        <Button
          startIcon={<RefreshRoundedIcon />}
          onClick={refetch}
          disabled={isLoading}
          variant="outlined"
          size="small"
        >
          Refresh
        </Button>
      </Stack>

      {error && (
        <Alert
          severity="error"
          sx={{ mb: 3 }}
          action={
            <Button color="inherit" size="small" onClick={refetch}>
              Retry
            </Button>
          }
        >
          {error}
        </Alert>
      )}

      {isLoading && !revenues && !sessions && <DashboardSkeleton />}

      {(revenues || sessions) && (
        <Grid container spacing={3}>
          <Grid item xs={12}>
            <Typography variant="h6" sx={{ mb: 2 }}>
              Revenue
            </Typography>
          </Grid>

          <Grid item xs={12} sm={6} md={4}>
            <StatCard
              icon={PaymentRoundedIcon}
              label="Today Revenue"
              value={formatNumber(revenues?.todayRevenue)}
              accent="primary"
              caption="Current day total"
            />
          </Grid>
          <Grid item xs={12} sm={6} md={4}>
            <StatCard
              icon={BarChartRoundedIcon}
              label="Yesterday Revenue"
              value={formatNumber(revenues?.yesterdayRevenue)}
              accent="primary"
              caption="Previous day total"
            />
          </Grid>
          <Grid item xs={12} sm={6} md={4}>
            <StatCard
              icon={PaymentRoundedIcon}
              label="Weekly Revenue"
              value={formatNumber(revenues?.weeklyRevenue)}
              accent="primary"
              caption="Last 7 days"
            />
          </Grid>
          <Grid item xs={12} sm={6} md={4}>
            <StatCard
              icon={PaymentRoundedIcon}
              label="Monthly Revenue"
              value={formatNumber(revenues?.monthlyRevenue)}
              accent="primary"
              caption="Last 30 days"
            />
          </Grid>
          <Grid item xs={12} sm={6} md={4}>
            <StatCard
              icon={PaymentRoundedIcon}
              label="Yearly Revenue"
              value={formatNumber(revenues?.yearlyRevenue)}
              accent="primary"
              caption="Year to date"
            />
          </Grid>
          <Grid item xs={12} sm={6} md={4}>
            <StatCard
              icon={PaymentRoundedIcon}
              label="Total Revenue"
              value={formatNumber(revenues?.totalRevenue)}
              accent="success"
              caption="All time total"
            />
          </Grid>

          {/* <Grid item xs={12}>
            <Typography variant="h6" sx={{ mt: 3, mb: 2 }}>
              Revenue Trend Chart
            </Typography>
          </Grid>
          <Grid item xs={12}>
            <Card variant="outlined" sx={{ p: 3, minHeight: 220 }}>
              <Typography variant="subtitle1" sx={{ mb: 1.5 }}>
                Revenue Trend Chart
              </Typography>
              <Box
                sx={{
                  height: 220,
                  display: "flex",
                  alignItems: "center",
                  justifyContent: "center",
                  border: "1px dashed",
                  borderColor: "divider",
                  borderRadius: 1,
                  color: "text.secondary",
                }}
              >
                Chart placeholder
              </Box>
            </Card>
          </Grid> */}

          <Grid item xs={12}>
            <Typography variant="h6" sx={{ mt: 3, mb: 2 }}>
              Sessions
            </Typography>
          </Grid>

          <Grid item xs={12} sm={6} md={4}>
            <StatCard
              icon={HistoryRoundedIcon}
              label="Total Sessions"
              value={formatNumber(sessions?.totalSessions)}
              accent="primary"
            />
          </Grid>
          <Grid item xs={12} sm={6} md={4}>
            <StatCard
              icon={PaymentRoundedIcon}
              label="Today Sessions"
              value={formatNumber(sessions?.todaySessions)}
              accent="primary"
            />
          </Grid>
          <Grid item xs={12} sm={6} md={4}>
            <StatCard
              icon={HistoryRoundedIcon}
              label="Active Sessions"
              value={formatNumber(sessions?.activeSessions)}
              accent="success"
            />
          </Grid>
          <Grid item xs={12} sm={6} md={4}>
            <StatCard
              icon={CheckCircleRoundedIcon}
              label="Completed Sessions"
              value={formatNumber(sessions?.completedSessions)}
              accent="success"
            />
          </Grid>
          <Grid item xs={12} sm={6} md={4}>
            <StatCard
              icon={CancelRoundedIcon}
              label="Cancelled Sessions"
              value={formatNumber(sessions?.cancelledSessions)}
              accent="error"
            />
          </Grid>
          <Grid item xs={12} sm={6} md={4}>
            <StatCard
              icon={AccessTimeRoundedIcon}
              label="Avg Parking Duration"
              value={averageDuration}
              accent="secondary"
              caption="Minutes per session"
            />
          </Grid>

          {lots?.length >= 0 && (
            <Grid item xs={12}>
              <Typography variant="h6" sx={{ mt: 3, mb: 2 }}>
                Parking Lots
              </Typography>

              <ReportsTable lots={lots} isLoading={isLoading} />
            </Grid>
          )}
        </Grid>
      )}
    </Box>
  );
}
