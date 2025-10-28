# Start a TCP listener on port 6474
$listener = [System.Net.Sockets.TcpListener]6474
$listener.Start()
$client = $listener.AcceptTcpClient()
