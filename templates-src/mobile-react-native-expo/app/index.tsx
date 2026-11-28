import { useState } from "react";
import { Button, StyleSheet, Text, View } from "react-native";

export default function Home() {
  const [count, setCount] = useState(0);
  return (
    <View style={styles.container}>
      <Text style={styles.title}>__TITLE__</Text>
      <Button title={`Count: ${count}`} onPress={() => setCount((c) => c + 1)} />
    </View>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, alignItems: "center", justifyContent: "center", gap: 12 },
  title: { fontSize: 24, fontWeight: "600" },
});
