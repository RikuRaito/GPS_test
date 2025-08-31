from flask import Flask, request
import datetime
import collections
import math

app = Flask(__name__)

users = {}

class User:
    def __init__(self, user_id,):
        self.user_id = user_id
        self.location_histry = collections.deque(maxlen=20) #念の為直近20件の情報を保持

    def add_location(self, lat, lon):
        self.location_histry.append((lat, lon))
    
    def latest_location(self):
        if self.location_histry:
            return self.location_histry[-1] #配列の中の最後の要素を返す（最新の位置情報）
        else:
            return None

def haversine(lat1, lon1, lat2, lon2):
    """2地点間の距離を計算する"""
    R = 6371000 #地球の半径
    phi1, phi2 = math.radians(lat1), math.radians(lat2)
    dphi = math.radians(lat2 - lat1)
    dlambda = math.radians(lon2 - lon1)

    a = math.sin(dphi/2)**2 + math.cos(phi1) * math.cos(phi2) * math.sin(dlambda/2)**2
    return 2 * R * math.atan2(math.sqrt(a), math.sqrt(1 - a))

def check_proximity(users, threshold=10):
    #複数のユーザーの最新位置を比較して，２人がthreshold(m)以内ならTrueを変えす
    user_ids = list(users.keys())
    for i in range(len(user_ids)):
        for j in range(i+1, len(user_ids)):
            loc1 = users[user_ids[i]].latest_location()
            loc2 = users[user_ids[j]].latest_location()
            if loc1 and loc2:
                lat1, lon1 = loc1
                lat2, lon2 = loc2
                distance = haversine(lat1, lon1, lat2, lon2)
                if distance <= threshold:
                    print(f"すれ違い成功: {user_ids[i]} と {user_ids[j]} が {distance:.2f}m")
                    return True
    return False


@app.route('/api/location', methods=["POST"])
def location():
    data = request.get_json()
    print(f"[{datetime.datetime.now()}], [userID: {data['userID']}] Lat: {data['latitude']} Lon: {data['longitude']}")
    user_id = data.get('userID')
    latitude = data.get('latitude')
    longitude = data.get('longitude')

    if user_id not in users:
        users[user_id] = User(user_id)

    users[user_id].add_location(latitude, longitude)

    if check_proximity(users):
        print("Success: Users are within the threshold")

    return {"status": "OK"}, 200

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5003, debug=True)