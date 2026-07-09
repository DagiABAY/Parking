import { Box, Card, Typography } from '@mui/material';

/**
 * Generic "icon + big number + label" card used for the top row of
 * headline counts (parking lots, drivers, attendants, active sessions).
 * `accent` picks a palette key to tint the icon badge; kept to a small
 * fixed set so the grid reads as one coherent system rather than
 * arbitrary colors per card.
 */
export default function StatCard({ icon: Icon, label, value, accent = 'primary', caption }) {
  return (
    <Card
      variant="outlined"
      sx={{
        p: 2.5,
        height: '100%',
        display: 'flex',
        flexDirection: 'column',
        gap: 1.5,
        transition: 'box-shadow 0.15s ease, transform 0.15s ease',
        '&:hover': { boxShadow: 4, transform: 'translateY(-1px)' },
      }}
    >
      <Box
        sx={{
          width: 40,
          height: 40,
          borderRadius: '10px',
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'center',
          bgcolor: (theme) => `${theme.palette[accent]?.main || theme.palette.primary.main}1A`,
          color: `${accent}.main`,
        }}
      >
        <Icon fontSize="small" />
      </Box>

      <Box>
        <Typography variant="h4" sx={{ fontSize: '1.75rem', lineHeight: 1.15 }}>
          {value}
        </Typography>
        <Typography variant="body2" color="text.secondary" sx={{ mt: 0.5 }}>
          {label}
        </Typography>
        {caption && (
          <Typography variant="caption" color="text.secondary" sx={{ display: 'block', mt: 0.25 }}>
            {caption}
          </Typography>
        )}
      </Box>
    </Card>
  );
}
