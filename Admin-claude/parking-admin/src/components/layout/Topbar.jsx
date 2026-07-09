import { useState } from 'react';
import {
  AppBar,
  Avatar,
  Box,
  IconButton,
  Menu,
  MenuItem,
  Toolbar,
  Typography,
  ListItemIcon,
  Divider,
} from '@mui/material';
import MenuRoundedIcon from '@mui/icons-material/MenuRounded';
import LogoutRoundedIcon from '@mui/icons-material/LogoutRounded';
import { useAuth } from '../../context/AuthContext';
import { SIDEBAR_WIDTH } from './Sidebar';

function initialsFrom(user) {
  if (user?.fullName) {
    return user.fullName
      .split(' ')
      .map((part) => part[0])
      .slice(0, 2)
      .join('')
      .toUpperCase();
  }
  return user?.phoneNumber?.slice(-2) || 'AD';
}

export default function Topbar({ onMenuClick, title = 'Dashboard' }) {
  const { user, logout } = useAuth();
  const [anchorEl, setAnchorEl] = useState(null);

  return (
    <AppBar
      position="fixed"
      elevation={0}
      sx={{
        width: { md: `calc(100% - ${SIDEBAR_WIDTH}px)` },
        ml: { md: `${SIDEBAR_WIDTH}px` },
        bgcolor: 'background.paper',
        color: 'text.primary',
        borderBottom: '1px solid',
        borderColor: 'divider',
      }}
    >
      <Toolbar sx={{ gap: 1 }}>
        <IconButton
          edge="start"
          onClick={onMenuClick}
          sx={{ display: { md: 'none' }, mr: 1 }}
          aria-label="Open navigation menu"
        >
          <MenuRoundedIcon />
        </IconButton>

        <Typography variant="h6" sx={{ fontSize: '1rem', flexGrow: 1 }}>
          {title}
        </Typography>

        <IconButton onClick={(e) => setAnchorEl(e.currentTarget)} aria-label="Open account menu" sx={{ p: 0.5 }}>
          <Avatar sx={{ width: 36, height: 36, bgcolor: 'primary.main', fontSize: '0.85rem', fontWeight: 600 }}>
            {initialsFrom(user)}
          </Avatar>
        </IconButton>

        <Menu anchorEl={anchorEl} open={Boolean(anchorEl)} onClose={() => setAnchorEl(null)}>
          <Box sx={{ px: 2, py: 1.25, minWidth: 200 }}>
            <Typography variant="subtitle2" noWrap>
              {user?.fullName || 'Admin User'}
            </Typography>
            <Typography variant="caption" color="text.secondary" noWrap sx={{ fontFamily: '"JetBrains Mono", monospace' }}>
              {user?.phoneNumber}
            </Typography>
          </Box>
          <Divider />
          <MenuItem onClick={logout}>
            <ListItemIcon>
              <LogoutRoundedIcon fontSize="small" />
            </ListItemIcon>
            Logout
          </MenuItem>
        </Menu>
      </Toolbar>
    </AppBar>
  );
}
