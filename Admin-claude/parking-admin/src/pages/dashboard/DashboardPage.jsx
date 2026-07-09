import { Alert, Box, Button, Card, Grid, Stack, Typography } from '@mui/material';
import RefreshRoundedIcon from '@mui/icons-material/RefreshRounded';
import LocalParkingRoundedIcon from '@mui/icons-material/LocalParkingRounded';
import DirectionsCarFilledRoundedIcon from '@mui/icons-material/DirectionsCarFilledRounded';
import BadgeRoundedIcon from '@mui/icons-material/BadgeRounded';
import GroupRoundedIcon from '@mui/icons-material/GroupRounded';
import { useAuth } from '../../context/AuthContext';
import { useDashboardStats } from '../../hooks/useDashboardStats';
import StatCard from '../../components/dashboard/StatCard';
import OccupancyGauge from '../../components/dashboard/OccupancyGauge';
import StatRow from '../../components/dashboard/StatRow';
import DashboardSkeleton from '../../components/dashboard/DashboardSkeleton';
import { formatNumber } from '../../utils/format';

export default function DashboardPage() {
  const { user } = useAuth();
  const { data, isLoading, error, refetch } = useDashboardStats();

  return (
    <Box>
      <Stack direction={{ xs: 'column', sm: 'row' }} justifyContent="space-between" alignItems={{ sm: 'center' }} spacing={1} sx={{ mb: 4 }}>
        <Box>
          <Typography variant="h4" sx={{ mb: 0.5 }}>
            Welcome back{user?.fullName ? `, ${user.fullName}` : ''}
          </Typography>
          <Typography variant="body2" color="text.secondary">
            Here's what's happening across your parking network today.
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
        <Alert severity="error" sx={{ mb: 3 }} action={<Button color="inherit" size="small" onClick={refetch}>Retry</Button>}>
          {error}
        </Alert>
      )}

      {isLoading && !data && <DashboardSkeleton />}

      {data && (
        <Grid container spacing={3}>
          {/* Headline counts */}
          <Grid item xs={12} sm={6} md={3}>
            <StatCard icon={LocalParkingRoundedIcon} label="Parking Lots" value={formatNumber(data.totalParkingLots)} accent="primary" />
          </Grid>
          <Grid item xs={12} sm={6} md={3}>
            <StatCard icon={GroupRoundedIcon} label="Drivers" value={formatNumber(data.totalDrivers)} accent="primary" />
          </Grid>
          <Grid item xs={12} sm={6} md={3}>
            <StatCard icon={BadgeRoundedIcon} label="Attendants" value={formatNumber(data.totalAttendants)} accent="primary" />
          </Grid>
          <Grid item xs={12} sm={6} md={3}>
            <StatCard
              icon={DirectionsCarFilledRoundedIcon}
              label="Active Sessions"
              value={formatNumber(data.activeSessions)}
              accent="success"
            />
          </Grid>

          {/* Occupancy */}
          <Grid item xs={12} md={5}>
            <Card variant="outlined" sx={{ p: 3, height: '100%' }}>
              <Typography variant="subtitle1" sx={{ mb: 2.5 }}>
                Space Occupancy
              </Typography>
              <OccupancyGauge percentage={data.occupancyPercentage} />
              <Box sx={{ mt: 3 }}>
                <StatRow label="Total spaces" value={formatNumber(data.totalSpaces)} />
                <StatRow label="Available" value={formatNumber(data.availableSpaces)} valueColor="success.main" />
                <StatRow label="Occupied" value={formatNumber(data.occupiedSpaces)} valueColor="secondary.main" />
              </Box>
            </Card>
          </Grid>

          <Grid item xs={12} md={7}>
            <Grid container spacing={3} sx={{ height: '100%' }}>
              {/* Revenue */}
              <Grid item xs={12}>
                <Card variant="outlined" sx={{ p: 3 }}>
                  <Typography variant="subtitle1" sx={{ mb: 1.5 }}>
                    Revenue
                  </Typography>
                  <Grid container spacing={3}>
                    <Grid item xs={6}>
                      <Typography variant="h4" sx={{ fontSize: '1.6rem' }}>
                        {formatNumber(data.todayRevenue)}
                      </Typography>
                      <Typography variant="caption" color="text.secondary">
                        Today
                      </Typography>
                    </Grid>
                    <Grid item xs={6}>
                      <Typography variant="h4" sx={{ fontSize: '1.6rem' }}>
                        {formatNumber(data.totalRevenue)}
                      </Typography>
                      <Typography variant="caption" color="text.secondary">
                        All time
                      </Typography>
                    </Grid>
                  </Grid>
                  <Box sx={{ mt: 2, pt: 2, borderTop: '1px solid', borderColor: 'divider' }}>
                    <StatRow label="Completed payments today" value={formatNumber(data.completedPaymentsToday)} valueColor="success.main" />
                    <StatRow label="Pending payments" value={formatNumber(data.pendingPayments)} valueColor="secondary.main" />
                  </Box>
                </Card>
              </Grid>

              {/* Today's activity */}
              <Grid item xs={12}>
                <Card variant="outlined" sx={{ p: 3 }}>
                  <Typography variant="subtitle1" sx={{ mb: 1.5 }}>
                    Today's Activity
                  </Typography>
                  <StatRow label="Sessions started today" value={formatNumber(data.todaySessions)} />
                  <StatRow label="Cancelled today" value={formatNumber(data.cancelledSessionsToday)} valueColor="error.main" />
                </Card>
              </Grid>
            </Grid>
          </Grid>
        </Grid>
      )}
    </Box>
  );
}
