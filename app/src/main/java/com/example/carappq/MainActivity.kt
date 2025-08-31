package com.example.carappq

import android.os.Bundle
import android.util.Log
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.tooling.preview.Preview
import com.example.carappq.ui.theme.CarAppQTheme

/**
 * Основная активность приложения CarAppQ
 * Управляет жизненным циклом приложения и настройкой UI
 */
class MainActivity : ComponentActivity() {
    
    companion object {
        private const val TAG = "MainActivity"
    }
    
    /**
     * Метод создания активности
     * Инициализирует UI и настраивает тему приложения
     * @param savedInstanceState состояние сохраненных данных активности
     */
    override fun onCreate(savedInstanceState: Bundle?) {
        Log.d(TAG, "onCreate: Инициализация MainActivity")
        super.onCreate(savedInstanceState)
        
        try {
            enableEdgeToEdge()
            Log.d(TAG, "onCreate: Edge-to-Edge режим включен")
            
            setContent {
                CarAppQTheme {
                    Scaffold(modifier = Modifier.fillMaxSize()) { innerPadding ->
                        Greeting(
                            name = "CarAppQ",
                            modifier = Modifier.padding(innerPadding)
                        )
                    }
                }
            }
            Log.d(TAG, "onCreate: UI успешно инициализирован")
        } catch (e: Exception) {
            Log.e(TAG, "onCreate: Ошибка при инициализации UI", e)
        }
    }
}

/**
 * Composable функция для отображения приветственного сообщения
 * @param name имя для отображения в приветствии
 * @param modifier модификатор для настройки внешнего вида
 */
@Composable
fun Greeting(name: String, modifier: Modifier = Modifier) {
    Text(
        text = "Добро пожаловать в $name!",
        modifier = modifier
    )
}

/**
 * Preview функция для предварительного просмотра Greeting компонента
 * Используется в Android Studio для быстрого просмотра UI
 */
@Preview(showBackground = true)
@Composable
fun GreetingPreview() {
    CarAppQTheme {
        Greeting("CarAppQ")
    }
}