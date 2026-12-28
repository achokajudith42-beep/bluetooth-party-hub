import '../models/speaker.dart';

class ConnectionManager {

    void connectSpeaker(Speaker speaker) {
        speaker.connected = true;
        speaker.online = true;
    }

        void disconnectSpeaker(Speaker speaker) {
            speaker.connected = false;
            speaker.online = false;
        }

        void reconnectSpeaker(Speaker speaker) {
            speaker.connected = true;
            speaker.online = true;
        }

        void connectAll(List<Speaker> speakers) {
            for (var speaker in speakers) {
                speaker.connected = true;
                speaker.online = true;
            }
        }

        void disconnectAll(List<Speaker> speakers) {
            for (var speaker in speakers) {
            speaker.connected = false;
            speaker.online = false;
            }
        }

        void reconnectAll(List<Speaker> speakers) {
            for (var speaker in speakers) {
                speaker.connected = true;
                speaker.online = true;
            }
        }
       
        void autoRecover(
          List<Speaker> speakers
        ) {

          for (var speaker in speakers) {

            if (!speaker.online) {

              speaker.online = true;
              speaker.connected = true;
            }
          }
        }
}