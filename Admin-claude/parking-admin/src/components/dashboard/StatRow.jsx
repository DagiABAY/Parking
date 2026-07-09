import { Box, Typography } from '@mui/material';

/**
 * Compact label + value pair used to list breakdown figures inside the
 * occupancy, revenue and activity cards (e.g. "Available spaces  9").
 */
export default function StatRow({ label, value, valueColor }) {
  return (
    <Box sx={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', py: 0.75 }}>
      <Typography variant="body2" color="text.secondary">
        {label}
      </Typography>
      <Typography
        variant="subtitle2"
        sx={{ fontFamily: '"JetBrains Mono", monospace', color: valueColor || 'text.primary' }}
      >
        {value}
      </Typography>
    </Box>
  );
}
