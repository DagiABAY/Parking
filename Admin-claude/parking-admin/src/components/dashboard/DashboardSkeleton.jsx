import { Card, Grid, Skeleton } from '@mui/material';

export default function DashboardSkeleton() {
  return (
    <Grid container spacing={3}>
      {Array.from({ length: 4 }).map((_, i) => (
        <Grid item xs={12} sm={6} md={3} key={i}>
          <Card variant="outlined" sx={{ p: 2.5, height: 132 }}>
            <Skeleton variant="rounded" width={40} height={40} sx={{ mb: 2, borderRadius: '10px' }} />
            <Skeleton variant="text" width="50%" height={32} />
            <Skeleton variant="text" width="70%" />
          </Card>
        </Grid>
      ))}

      <Grid item xs={12} md={5}>
        <Card variant="outlined" sx={{ p: 3, height: 320 }}>
          <Skeleton variant="text" width="40%" height={28} sx={{ mb: 3 }} />
          <Skeleton variant="circular" width={168} height={168} sx={{ mx: 'auto', mb: 3 }} />
          <Skeleton variant="text" />
          <Skeleton variant="text" />
        </Card>
      </Grid>

      <Grid item xs={12} md={7}>
        <Grid container spacing={3}>
          {Array.from({ length: 2 }).map((_, i) => (
            <Grid item xs={12} key={i}>
              <Card variant="outlined" sx={{ p: 3, height: 148 }}>
                <Skeleton variant="text" width="35%" height={28} sx={{ mb: 2 }} />
                <Skeleton variant="text" />
                <Skeleton variant="text" width="60%" />
              </Card>
            </Grid>
          ))}
        </Grid>
      </Grid>
    </Grid>
  );
}
