import { SafeAreaView, StyleSheet, Text, View } from 'react-native';

function App() {
  return (
    <SafeAreaView style={styles.container}>
      <View style={styles.content}>
        <Text style={styles.title}>AWS Face Liveness</Text>

        <Text style={styles.description}>
          React Native native-module setup is ready.
        </Text>

        <Text style={styles.status}>
          Next: implement native AWS credentials and liveness.
        </Text>
      </View>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
  },
  content: {
    flex: 1,
    justifyContent: 'center',
    alignItems: 'center',
    padding: 24,
  },
  title: {
    fontSize: 24,
    fontWeight: '700',
    marginBottom: 12,
  },
  description: {
    fontSize: 16,
    textAlign: 'center',
    marginBottom: 12,
  },
  status: {
    fontSize: 14,
    textAlign: 'center',
    color: '#666',
  },
});

export default App;
