import { OnGatewayConnection, SubscribeMessage, WebSocketGateway, WebSocketServer } from '@nestjs/websockets';
import { Server, Socket } from 'socket.io';

@WebSocketGateway({ namespace: '/realtime', cors: { origin: true, credentials: true } })
export class RealtimeGateway implements OnGatewayConnection {
  @WebSocketServer() server!: Server;
  handleConnection(client: Socket) { client.emit('connected', { id: client.id }); }
  @SubscribeMessage('join:region')
  joinRegion(client: Socket, region: string) { client.join(`region:${region}`); return { joined: region }; }
  emitAlert(alert: { region: string | null; isNational: boolean }) {
    this.server.emit('alert:new', alert);
    if (alert.region && !alert.isNational) this.server.to(`region:${alert.region}`).emit('alert:new', alert);
  }
  emitSos(sos: { id: string; userId: string; status: string }) { this.server.emit('sos:update', sos); }
}
