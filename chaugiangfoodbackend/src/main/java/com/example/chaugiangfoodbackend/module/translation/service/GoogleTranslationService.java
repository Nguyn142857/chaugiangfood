package com.example.chaugiangfoodbackend.module.translation.service;

import com.fasterxml.jackson.annotation.JsonProperty;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientException;
import org.springframework.web.client.RestClientResponseException;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;

@Service
public class GoogleTranslationService {
    private static final String GOOGLE_TRANSLATE_URL =
            "https://translation.googleapis.com/language/translate/v2";

    private final RestClient restClient = RestClient.create();
    private final String apiKey;

    public GoogleTranslationService(@Value("${google.translate.api-key:}") String apiKey) {
        this.apiKey = apiKey;
    }

    public List<String> translate(List<String> texts, String targetLanguage) {
        if (apiKey.isBlank()) {
            throw new ResponseStatusException(
                    HttpStatus.SERVICE_UNAVAILABLE,
                    "Google Cloud Translation API is not configured"
            );
        }

        try {
            GoogleTranslationResponse response = restClient.post()
                    .uri(GOOGLE_TRANSLATE_URL + "?key={key}", apiKey)
                    .body(new GoogleTranslationRequest(texts, targetLanguage, "text"))
                    .retrieve()
                    .body(GoogleTranslationResponse.class);

            if (response == null || response.data() == null || response.data().translations() == null) {
                throw new ResponseStatusException(
                        HttpStatus.BAD_GATEWAY,
                        "Google Translate returned an invalid response"
                );
            }

            List<String> translations = response.data().translations().stream()
                    .map(GoogleTranslation::translatedText)
                    .toList();
            if (translations.size() != texts.size()) {
                throw new ResponseStatusException(
                        HttpStatus.BAD_GATEWAY,
                        "Google Translate returned an invalid response"
                );
            }
            return translations;
        } catch (RestClientResponseException exception) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_GATEWAY,
                    "Google Cloud Translation request failed"
            );
        } catch (RestClientException exception) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_GATEWAY,
                    "Google Cloud Translation is unreachable"
            );
        }
    }

    private record GoogleTranslationRequest(List<String> q, String target, String format) {
    }

    private record GoogleTranslationResponse(GoogleTranslationData data) {
    }

    private record GoogleTranslationData(List<GoogleTranslation> translations) {
    }

    private record GoogleTranslation(@JsonProperty("translatedText") String translatedText) {
    }
}
